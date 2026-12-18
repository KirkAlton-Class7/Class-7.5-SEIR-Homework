"""Offline workload checks. Run python3 -m unittest discover -s gates/tests."""
import hashlib
import json
from pathlib import Path
import subprocess
import sys
import unittest
from unittest.mock import patch
from uuid import UUID

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import verify_phase_2_gates as verifier


SUB = str(UUID(int=1))
TENANT = str(UUID(int=2))
GROUP = f"/subscriptions/{SUB}/resourceGroups/SEIR-ARC-RG"
STORAGE = "seir" + hashlib.sha256(SUB.encode()).hexdigest()[:16]
ARC = GROUP + "/providers/Microsoft.HybridCompute/machines/seir-crosscloud-01"
STORAGE_ID = f"{GROUP}/providers/Microsoft.Storage/storageAccounts/{STORAGE}"
INVENTORY = STORAGE_ID + "/blobServices/default/containers/seir-inventory"
BLOB = STORAGE_ID + "/blobServices/default/containers/seir-evidence"
BLOB_READER = "2a2b9908-6ea1-4ae2-8e65-a410df84e7d1"


class WorkloadChecks(unittest.TestCase):
    def configure(self, grants=("r2d2", "c3po"), staged=False):
        self.agents, self.identities, self.trust, self.roles = {}, {}, {}, {}
        self.custom = {"value": []}
        self.storage = {
            STORAGE_ID: {"allowBlobPublicAccess": False, "allowSharedKeyAccess": False,
                         "defaultToOAuthAuthentication": True, "supportsHttpsTrafficOnly": True},
            INVENTORY: {"publicAccess": "None"},
            BLOB: {"publicAccess": "None"},
        }
        specs = [("r2d2", "arc-inventory", INVENTORY), ("c3po", "document-reader", BLOB)]
        for i, (key, purpose, scope) in enumerate(specs):
            identity = GROUP + f"/providers/Microsoft.ManagedIdentity/userAssignedIdentities/seir-{key}-{purpose}"
            principal, client = str(UUID(int=10 + i)), str(UUID(int=20 + i))
            subject = f"repo:KirkAlton-Class7/Class-7.5-SEIR-Homework:environment:seir-{key}"
            assignment = f"{scope}/providers/Microsoft.Authorization/roleAssignments/{UUID(int=30 + i)}"
            self.agents[key] = {
                "identity_id": identity, "principal_id": principal, "client_id": client,
                "assignment_id": assignment if key in grants else None,
                "subject": None if staged else subject,
                "container_url": f"https://{STORAGE}.blob.core.windows.net/{scope.split('/')[-1]}",
            }
            self.identities[identity] = {"id": identity, "properties": {
                "tenantId": TENANT, "principalId": principal, "clientId": client,
            }}
            self.trust[identity] = {"value": [] if staged else [{
                "name": f"seir-{key}-github",
                "properties": {
                    "subject": subject, "issuer": "https://token.actions.githubusercontent.com",
                    "audiences": ["api://AzureADTokenExchange"],
                }
            }]}
            allowed = [{
                "principalId": principal, "principalType": "ServicePrincipal", "scope": scope.upper(),
                "id": assignment.upper(),
                "roleDefinitionId": f"/subscriptions/{SUB}/providers/Microsoft.Authorization/roleDefinitions/{BLOB_READER}",
            }] if key in grants else []
            self.roles[principal] = {None: allowed.copy(), ARC: [], INVENTORY: [], BLOB: [], scope: allowed}

    def setUp(self):
        self.configure()

    def fake_read(self, *cmd):
        if cmd[0] == "terraform":
            return self.agents
        if cmd[:3] == ("az", "account", "show"):
            return {"id": SUB, "tenant": TENANT}
        if cmd[:4] == ("az", "role", "assignment", "list"):
            self.assertIn("--include-groups", cmd)
            self.assertEqual(cmd[cmd.index("--fill-principal-name") + 1], "false")
            self.assertEqual(cmd[cmd.index("--subscription") + 1], SUB)
            principal = cmd[cmd.index("--assignee-object-id") + 1]
            scope = None
            if "--all" not in cmd:
                self.assertIn("--include-inherited", cmd)
                scope = cmd[cmd.index("--scope") + 1]
            return self.roles[principal][scope]
        self.assertEqual(cmd[:3], ("az", "rest", "--url"))
        path = cmd[3].removeprefix("https://management.azure.com").split("?")[0]
        if path.endswith("/roleDefinitions"):
            self.assertIn("SEIR%20Arc%20Machine%20Inventory", cmd[3])
            return self.custom
        if path in self.storage:
            return {"id": path, "properties": self.storage[path]}
        if path.endswith("/federatedIdentityCredentials"):
            return self.trust[path.rsplit("/", 1)[0]]
        return self.identities[path]

    def check(self, should_pass, **options):
        checks = {}
        with patch.object(verifier, "agent_read", side_effect=self.fake_read):
            verifier.agent_checks(checks, **options)
        self.assertTrue(checks)
        self.assertEqual(all(checks.values()), should_pass, checks)
        self.assertNotIn(SUB, json.dumps(checks))

    def test_staged_then_federated_and_each_revocation(self):
        self.configure((), staged=True)
        self.check(True, staged=True)
        self.check(False)
        for state, grants in (("both", ("r2d2", "c3po")), ("c3po", ("c3po",)), ("none", ()), ("r2d2", ("r2d2",))):
            with self.subTest(state=state):
                self.configure(grants)
                self.check(True, expected_grants=state)
                self.check(True)
                self.check(False, staged=True)
                self.check(False, expected_grants="none" if grants else "both")

    def test_inherited_group_access_outside_or_after_revocation(self):
        for scope in (None, ARC, INVENTORY, BLOB):
            with self.subTest(scope=scope):
                self.configure(("c3po",))
                principal = self.agents["r2d2"]["principal_id"]
                self.roles[principal][scope].append({
                    "scope": GROUP, "principalType": "Group", "principalId": str(UUID(int=600)),
                })
                self.check(False, expected_grants="c3po")

    def test_no_legacy_definition_or_arc_roles(self):
        with patch.dict(self.custom, {"value": [{"name": "old-role"}]}):
            self.check(False)
        for agent in self.agents.values():
            principal = agent["principal_id"]
            with patch.dict(self.roles[principal], {ARC: [{"scope": ARC}]}):
                self.check(False)

    def test_storage_flags_and_container_privacy(self):
        for flag, required in self.storage[STORAGE_ID].items():
            with self.subTest(flag=flag), patch.dict(self.storage[STORAGE_ID], {flag: not required}):
                self.check(False)
        for scope in (BLOB, INVENTORY):
            for visibility in ("Blob", "Container", None):
                with self.subTest(scope=scope, visibility=visibility):
                    with patch.dict(self.storage[scope], {"publicAccess": visibility}):
                        self.check(False)

    def test_wrong_role_principal_or_scope(self):
        for key, scope, sibling in (("r2d2", INVENTORY, BLOB), ("c3po", BLOB, INVENTORY)):
            row = self.roles[self.agents[key]["principal_id"]][scope][0]
            for field, value in (("scope", STORAGE_ID), ("scope", sibling), ("scope", ARC),
                                 ("principalId", TENANT), ("principalType", "Group"), ("id", "wrong"),
                                 ("condition", "unexpected"), ("roleDefinitionId", str(UUID(int=3)))):
                with self.subTest(agent=key, field=field), patch.dict(row, {field: value}):
                    self.check(False)

    def test_cross_container_grants_always_fail(self):
        for key, sibling in (("r2d2", BLOB), ("c3po", INVENTORY)):
            agent = self.agents[key]
            with patch.dict(self.roles[agent["principal_id"]], {sibling: [{"scope": sibling}]}):
                self.check(False)
            with patch.dict(agent, {"container_url": f"https://{STORAGE}.blob.core.windows.net/{sibling.split('/')[-1]}"}):
                self.check(False)

    def test_reject_incorrect_identity_or_storage_target(self):
        for field in ("principal_id", "client_id", "identity_id", "container_url"):
            with self.subTest(field=field), patch.dict(self.agents["c3po"], {field: str(UUID(int=999))}):
                self.check(False)
        self.agents["unexpected-secret-key"] = {}
        self.check(False)

    def test_reject_extra_trust_wrong_audience_and_matching_unapproved_state(self):
        agent = self.agents["r2d2"]
        trust = self.trust[agent["identity_id"]]
        props = trust["value"][0]["properties"]
        with patch.dict(trust, {"value": trust["value"] * 2}):
            self.check(False)
        with patch.dict(props, {"audiences": ["api://AzureADTokenExchange", "unauthorized"]}):
            self.check(False)
        with patch.dict(props, {"issuer": "https://other.example.org"}):
            self.check(False)
        agent["subject"] = props["subject"] = self.agents["c3po"]["subject"]
        self.check(False)

    def test_empty_first_page_cannot_certify_no_trust_or_custom_role(self):
        self.configure((), staged=True)
        for response in (self.custom, *self.trust.values()):
            with patch.dict(response, {"nextLink": "https://example.org/next"}):
                self.check(False, staged=True)

    def test_failed_read_is_redacted_and_never_passes(self):
        checks = {}
        error = subprocess.CalledProcessError(1, ["az", "secret"], stderr="secret")
        with patch.object(subprocess, "check_output", side_effect=error) as cli:
            verifier.agent_checks(checks, staged=True)
        self.assertEqual(cli.call_args.kwargs["stderr"], subprocess.DEVNULL)
        self.assertFalse(all(checks.values()))
        self.assertNotIn("secret", json.dumps(checks))


if __name__ == "__main__":
    unittest.main()
