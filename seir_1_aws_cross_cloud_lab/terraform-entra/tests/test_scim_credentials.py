import json
import os
import unittest
from unittest.mock import patch

from scripts import set_scim_credentials


class CredentialsTest(unittest.TestCase):
    @patch.dict(os.environ, {"SEIR_SCIM_TOKEN": "fixture", "SEIR_TENANT_ID": "tenant",
                             "SEIR_SCIM_ENDPOINT": "https://example.test/scim/v2", "SEIR_SP_ID": "sp"})
    @patch.object(set_scim_credentials, "urlopen")
    @patch.object(set_scim_credentials, "check_output")
    def test_token_goes_only_to_the_assigned_scope_graph_request(self, cli, graph):
        def cli_token(args, text):
            self.assertNotIn("SEIR_SCIM_TOKEN", os.environ)
            self.assertIn("tenant", args)
            return "test-graph-token"
        cli.side_effect = cli_token
        graph.return_value.__enter__.return_value.status = 204
        set_scim_credentials.main()
        request = graph.call_args.args[0]
        self.assertEqual(request.full_url, "https://graph.microsoft.com/v1.0/servicePrincipals/sp/synchronization/secrets")
        self.assertEqual(request.get_method(), "PUT")
        values = {item["key"]: item["value"] for item in json.loads(request.data)["value"]}
        self.assertEqual(values, {"SecretToken": "fixture", "BaseAddress": "https://example.test/scim/v2", "SyncAll": "false"})
