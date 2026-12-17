"""Prove one workload's read permissions without logging tokens or resource data."""
from email.utils import formatdate
import hashlib
import http.client
import json
import os
from pathlib import Path
import subprocess
import uuid
from xml.etree import ElementTree

ARM = "management.azure.com"
API = "?api-version=2025-01-13"
FIXTURE = Path(__file__).resolve().parents[1] / "evidence/phase-2/probe.txt"


def token(audience):
    # A revoked identity can log into the tenant without a visible subscription.
    try:
        value = subprocess.check_output(
            ["az", "account", "get-access-token", "--resource", audience,
             "--query", "accessToken", "--output", "tsv"],
            text=True, stderr=subprocess.DEVNULL, timeout=30,
        ).strip()
    except (OSError, subprocess.SubprocessError, UnicodeError):
        raise SystemExit("FAIL Azure CLI token request failed") from None
    if not value or not value.isascii() or not value.isprintable() or " " in value:
        raise SystemExit("FAIL Azure CLI returned an invalid token")
    return value


def verify_body(response, host, path):
    """Accept only the intended document, machine, or explicit RBAC error."""
    if response.status == 403:
        body = response.read(65536)
        if host == ARM:
            code = json.loads(body)["error"]["code"]
            if code == "AuthorizationFailed":
                return code
        elif ElementTree.fromstring(body).findtext("Code") == "AuthorizationPermissionMismatch":
            return "AuthorizationPermissionMismatch"
    elif host == ARM:
        resource = json.loads(response.read(1024 * 1024))
        if resource["id"].lower() == path.split("?")[0].lower():
            return "machine ID verified"
    else:
        fixture = FIXTURE.read_bytes()
        body = response.read(len(fixture) + 1)
        if fixture and hashlib.sha256(body).digest() == hashlib.sha256(fixture).digest():
            return "fixture SHA-256 verified"
    return None


def probe(label, host, path, access_token, expected):
    # HTTPSConnection never follows a redirect with our Authorization header.
    connection = http.client.HTTPSConnection(host, timeout=20)
    headers = {"Authorization": "Bearer " + access_token}
    if host != ARM:
        headers["x-ms-date"] = formatdate(usegmt=True)
        headers["x-ms-version"] = "2023-11-03"
    status = "unavailable"
    proof = None
    try:
        connection.request("GET", path, headers=headers)
        with connection.getresponse() as response:
            status = response.status
            # Never read a body on unexpected access, especially run command data.
            if status == expected:
                proof = verify_body(response, host, path)
    except (OSError, http.client.HTTPException, ValueError, TypeError, KeyError,
            AttributeError, ElementTree.ParseError):
        # Do not print exception text. It can include tokens or untrusted body data.
        pass
    finally:
        connection.close()
    print(f"{'PASS' if proof else 'FAIL'} {label} expected {expected}, received {status}"
          f" ({proof or 'no matching proof'})")
    return bool(proof)


def main():
    try:
        subscription = str(uuid.UUID(os.environ["SUBSCRIPTION_ID"]))
        agent = os.environ["AGENT"]
        state = os.environ["EXPECTED"]
    except (KeyError, ValueError):
        raise SystemExit("FAIL missing workload input or invalid subscription ID") from None
    if agent not in {"r2d2", "c3po"} or state not in {"granted", "revoked"}:
        raise SystemExit("FAIL unknown workload or grant state")

    print(f"Workload {agent} | expected grant state {state}")
    account = "seir" + hashlib.sha256(subscription.encode()).hexdigest()[:16]
    machine = (f"/subscriptions/{subscription}/resourceGroups/SEIR-ARC-RG"
               "/providers/Microsoft.HybridCompute/machines/seir-crosscloud-01")
    arm_token = token("https://management.azure.com/")
    storage_token = token("https://storage.azure.com/")
    inventory = probe("Arc machine", ARM, machine + API, arm_token,
                      200 if agent == "r2d2" and state == "granted" else 403)
    commands = probe("Arc child run commands", ARM, machine + "/runCommands" + API,
                     arm_token, 403)
    document = probe("Private blob", f"{account}.blob.core.windows.net",
                     "/seir-evidence/probe.txt", storage_token,
                     200 if agent == "c3po" and state == "granted" else 403)
    if not (inventory and commands and document):
        raise SystemExit("FAIL workload permissions differ from the expected matrix")


if __name__ == "__main__":
    main()
