"""Check configured Phase 2 deployments using Terraform outputs and live cloud reads."""
import argparse
import datetime
import hashlib
import json
from pathlib import Path
import subprocess
from urllib.parse import quote
from uuid import UUID

LAB = Path(__file__).resolve().parents[1]
GRAPH = "https://graph.microsoft.com/v1.0"


def read(*command):
    return json.loads(subprocess.check_output(command, text=True))


def graph(path):
    return read("az", "rest", "--url", GRAPH + path, "-o", "json")


def output(root, key):
    return read("terraform", f"-chdir={LAB / root}", "output", "-json", key)


def assignments(principal, scope, groups=False):
    args = ["az", "role", "assignment", "list", "--scope", scope,
            "--assignee", principal, "--include-inherited", "-o", "json"]
    if groups:
        args.append("--include-groups")
    return read(*args)


def human_checks(args, checks):
    pilot = output("terraform-entra", "pilot")
    group = pilot["group_id"]
    arc = pilot["arc_id"]
    checks["group"] = graph(f"/groups/{group}?$select=securityEnabled")["securityEnabled"]
    checks["pilot provisioned"] = bool(pilot["users"])
    members = graph(f"/groups/{group}/members?$select=id")
    expected_ids = {user["id"] for user in pilot["users"].values()}
    checks["exact group membership"] = (
        not members.get("@odata.nextLink")
        and {member["id"] for member in members["value"]} == (set() if args.login == "removed" else expected_ids)
    )
    checks["expected pilot policy present or absent"] = bool(pilot["policy_id"]) == (args.login != "bootstrap")
    if pilot["policy_id"]:
        policy = graph("/identity/conditionalAccess/policies/" + pilot["policy_id"].split("/")[-1])
        conditions = policy["conditions"]
        report_only = args.login == "report-only"
        checks["MFA report only" if report_only else "MFA enforced"] = (
            policy["state"] == ("enabledForReportingButNotEnforced" if report_only else "enabled")
            and policy["grantControls"]["builtInControls"] == ["mfa"]
            and conditions["applications"]["includeApplications"] == ["All"]
            and conditions["clientAppTypes"] == ["all"]
            and conditions["users"]["includeGroups"] == [group]
            and not conditions["users"].get("includeRoles")
            and set(conditions["users"]["includeUsers"]) == expected_ids
            and not any(value for block in conditions.values() if isinstance(block, dict)
                        for key, value in block.items() if key.startswith("exclude"))
        )
    for key, user in pilot["users"].items():
        uid = user["id"]
        account = graph(f"/users/{uid}?$select=userPrincipalName,userType,accountEnabled,assignedPlans")
        checks[key + " active Entra P2 service plan"] = any(
            plan["servicePlanId"] == "eec0eb4f-6444-4f95-aba0-50c24d67f998"
            and plan["capabilityStatus"] == "Enabled" for plan in account["assignedPlans"]
        )
        checks[key + " member account"] = (
            account["accountEnabled"] and account["userType"] == "Member"
            and account["userPrincipalName"].lower() == user["upn"].lower()
        )
        member = read("az", "ad", "group", "member", "check", "--group", group,
                      "--member-id", uid, "-o", "json")["value"]
        checks[key + " membership"] = member == (args.login != "removed")
        roles = assignments(uid, arc, groups=True)
        expected = [] if args.login != "granted" else [(group, "Virtual Machine User Login", arc.lower())]
        checks[key + " effective roles"] = [
            (role["principalId"], role["roleDefinitionName"], role["scope"].lower())
            for role in roles
        ] == expected
    grants = assignments(group, arc)
    expected_group = [("Virtual Machine User Login", arc.lower())] if args.login in ("granted", "removed") else []
    checks["group grant"] = [
        (role["roleDefinitionName"], role["scope"].lower()) for role in grants
    ] == expected_group


WORKLOADS = {"r2d2": "arc-inventory", "c3po": "document-reader"}
REPOSITORY = "KirkAlton-Class7/Class-7.5-SEIR-Homework"
BLOB_READER = "2a2b9908-6ea1-4ae2-8e65-a410df84e7d1"
LEGACY_INVENTORY_ROLE = "SEIR Arc Machine Inventory"
CONTAINERS = {"r2d2": "seir-inventory", "c3po": "seir-evidence"}


def agent_read(*command):
    # CLI failures can contain raw resource IDs, URLs or response bodies.
    return json.loads(subprocess.check_output(command, text=True, stderr=subprocess.DEVNULL, timeout=60))


def arm_collection(path):
    response = agent_read("az", "rest", "--url", "https://management.azure.com" + path, "-o", "json")
    # Each query expects at most one result. Never certify a partial response.
    if response.get("nextLink") or not isinstance(response["value"], list):
        raise ValueError("Incomplete ARM collection")
    return response["value"]


def storage_properties(resource_id):
    # Read management-plane properties only. No storage keys, SAS or blob contents.
    resource = agent_read("az", "rest", "--url",
                          f"https://management.azure.com{resource_id}?api-version=2023-05-01", "-o", "json")
    if resource["id"].lower() != resource_id.lower():
        raise ValueError("Unexpected storage resource")
    return resource["properties"]


def workload_roles(principal, subscription, scope=None):
    # ARM assignedTo includes nested group grants. Skip Graph lookups for display names.
    selection = ["--scope", scope, "--include-inherited"] if scope else ["--all"]
    roles = agent_read(
        "az", "role", "assignment", "list", "--subscription", subscription,
        "--assignee-object-id", principal, "--include-groups", *selection,
        "--fill-principal-name", "false", "--fill-role-definition-name", "false", "-o", "json",
    )
    if not isinstance(roles, list):
        raise ValueError("Incomplete assignment list")
    return roles


def exact_assignment(roles, principal, scope, assignment_id):
    if assignment_id is None:
        return roles == []
    if len(roles) != 1:
        return False
    role = roles[0]
    assignment_guid = UUID(assignment_id.split("/")[-1])
    expected_id = f"{scope}/providers/Microsoft.Authorization/roleAssignments/{assignment_guid}"
    return (
        role["id"].lower() == assignment_id.lower() == expected_id.lower()
        and role["principalId"].lower() == principal
        and role["principalType"] == "ServicePrincipal"
        and role["scope"].lower() == scope.lower()
        and not role.get("condition")
        and role["roleDefinitionId"].split("/")[-1].lower() == BLOB_READER
    )


def check_workloads(checks, staged, expected_grants):
    agents = agent_read("terraform", f"-chdir={LAB / 'terraform-agents'}", "output", "-json", "agents")
    checks["both identities"] = isinstance(agents, dict) and set(agents) == set(WORKLOADS)
    if not checks["both identities"]:
        return
    account = agent_read("az", "account", "show", "--query", "{id:id,tenant:tenantId}", "-o", "json")
    subscription = str(UUID(account["id"]))
    group = f"/subscriptions/{subscription}/resourceGroups/SEIR-ARC-RG"
    storage = "seir" + hashlib.sha256(subscription.encode()).hexdigest()[:16]
    arc = f"{group}/providers/Microsoft.HybridCompute/machines/seir-crosscloud-01"
    storage_id = f"{group}/providers/Microsoft.Storage/storageAccounts/{storage}"
    scopes = {key: f"{storage_id}/blobServices/default/containers/{name}" for key, name in CONTAINERS.items()}
    query = quote(f"roleName eq '{LEGACY_INVENTORY_ROLE}'")
    checks["legacy inventory role removed"] = not arm_collection(
        f"{group}/providers/Microsoft.Authorization/roleDefinitions?api-version=2022-04-01&$filter={query}"
    )
    flags = storage_properties(storage_id)
    checks["storage blocks anonymous blobs"] = flags["allowBlobPublicAccess"] is False
    checks["storage disables shared keys"] = flags["allowSharedKeyAccess"] is False
    checks["storage defaults to Entra authentication"] = flags["defaultToOAuthAuthentication"] is True
    checks["storage requires HTTPS"] = flags["supportsHttpsTrafficOnly"] is True
    checks["distinct workload identities"] = all(
        len({UUID(a[field]) for a in agents.values()}) == 2 for field in ("client_id", "principal_id")
    )
    for key, purpose in WORKLOADS.items():
        agent = agents[key]
        checks[key + " expected container"] = (
            agent["container_url"] == f"https://{storage}.blob.core.windows.net/{CONTAINERS[key]}"
        )
        checks[key + " private container"] = storage_properties(scopes[key])["publicAccess"] == "None"
        identity = f"{group}/providers/Microsoft.ManagedIdentity/userAssignedIdentities/seir-{key}-{purpose}"
        live = agent_read("az", "rest", "--url", f"https://management.azure.com{identity}?api-version=2023-01-31",
                          "-o", "json")
        props = live["properties"]
        principal = str(UUID(props["principalId"]))
        checks[key + " managed identity"] = (
            live["id"].lower() == identity.lower() == agent["identity_id"].lower()
            and UUID(props["tenantId"]) == UUID(account["tenant"])
            and UUID(props["clientId"]) == UUID(agent["client_id"])
            and principal == agent["principal_id"].lower()
        )
        assignment = agent["assignment_id"]
        granted = assignment is not None
        if staged or expected_grants is not None:
            granted = not staged and expected_grants in ("both", key)
        checks[key + (" grant expected" if granted else " revocation expected")] = granted == (assignment is not None)
        roles = workload_roles(principal, subscription)
        scoped = workload_roles(principal, subscription, scopes[key])
        other = "c3po" if key == "r2d2" else "r2d2"
        checks[key + " no cross-workload roles"] = workload_roles(principal, subscription, scopes[other]) == []
        checks[key + " no Arc roles"] = workload_roles(principal, subscription, arc) == []
        checks[key + " subscription roles including groups"] = exact_assignment(
            roles, principal, scopes[key], assignment
        )
        checks[key + " scoped roles including inheritance"] = exact_assignment(
            scoped, principal, scopes[key], assignment
        )
        credentials = arm_collection(f"{identity}/federatedIdentityCredentials?api-version=2023-01-31")
        if staged:
            checks[key + " no trust or grants"] = (
                assignment is None and not roles and not scoped and agent["subject"] is None and not credentials
            )
            continue
        subject = f"repo:{REPOSITORY}:environment:seir-{key}"
        checks[key + " federation configured"] = len(credentials) == 1 and (
            credentials[0]["name"] == f"seir-{key}-github"
            and credentials[0]["properties"]["issuer"] == "https://token.actions.githubusercontent.com"
            and credentials[0]["properties"]["subject"] == agent["subject"] == subject
            and credentials[0]["properties"]["audiences"] == ["api://AzureADTokenExchange"]
        )


def agent_checks(checks, *, staged=False, expected_grants=None):
    try:
        check_workloads(checks, staged, expected_grants)
    except (OSError, subprocess.SubprocessError, ValueError, KeyError, TypeError, AttributeError, IndexError):
        checks["workload reads complete and well formed"] = False


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--login", choices=["bootstrap", "report-only", "granted", "removed", "revoked"])
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--agents", action="store_true")
    mode.add_argument("--staged-agents", action="store_true")
    parser.add_argument("--expected-grants", choices=["none", "r2d2", "c3po", "both"],
                        help="With --agents, assert which workloads should retain grants after this operation.")
    parser.add_argument("--report", type=Path, required=True)
    args = parser.parse_args()
    if not (args.login or args.agents or args.staged_agents):
        parser.error("Choose --login, --agents or --staged-agents")
    if args.expected_grants and not args.agents:
        parser.error("--expected-grants requires --agents")
    checks = {}
    if args.login:
        human_checks(args, checks)
    if args.agents or args.staged_agents:
        agent_checks(checks, staged=args.staged_agents, expected_grants=args.expected_grants)
    report = {
        "utc": datetime.datetime.now(datetime.timezone.utc).isoformat(),
        "login": args.login, "checks": checks,
        "agents": "staged" if args.staged_agents else "federated" if args.agents else None,
        "manual": ["MFA challenge and rejection", "Fresh RDP sessions",
                   "Federated workflow read matrix and revocation"],
    }
    args.report.parent.mkdir(parents=True, exist_ok=True)
    args.report.write_text(json.dumps(report, indent=2) + "\n")
    for name, passed in checks.items():
        print("PASS" if passed else "FAIL", name)
    if not all(checks.values()):
        raise SystemExit(1)


if __name__ == "__main__":
    main()
