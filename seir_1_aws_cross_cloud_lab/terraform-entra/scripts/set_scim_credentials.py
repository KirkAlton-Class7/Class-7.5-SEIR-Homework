"""Install Entra synchronization credentials using a tenant-scoped Azure CLI token."""

import json
import os
from subprocess import check_output
from urllib.error import HTTPError
from urllib.request import Request, urlopen


def main():
    token = os.environ.pop("SEIR_SCIM_TOKEN", "")
    if not token:
        raise SystemExit("Supply the ephemeral scim_token for SCIM credential installation.")
    access_token = check_output([
        "az", "account", "get-access-token", "--tenant", os.environ["SEIR_TENANT_ID"],
        "--resource-type", "ms-graph", "--query", "accessToken", "-o", "tsv",
    ], text=True).strip()
    body = {"value": [
        {"key": "BaseAddress", "value": os.environ["SEIR_SCIM_ENDPOINT"]},
        {"key": "SecretToken", "value": token},
        {"key": "SyncAll", "value": "false"},
    ]}
    url = f"https://graph.microsoft.com/v1.0/servicePrincipals/{os.environ['SEIR_SP_ID']}/synchronization/secrets"
    request = Request(url, method="PUT", data=json.dumps(body).encode(), headers={
        "Authorization": f"Bearer {access_token}", "Content-Type": "application/json",
    })
    try:
        with urlopen(request, timeout=30) as response:
            if response.status != 204:
                raise SystemExit(f"Unexpected Graph status {response.status}")
    except HTTPError as error:
        raise SystemExit(f"Graph credential write failed: HTTP {error.code}, request-id {error.headers.get('request-id')}") from None


if __name__ == "__main__":
    main()
