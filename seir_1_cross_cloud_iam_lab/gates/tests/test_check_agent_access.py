"""Offline checks for the GitHub workload proof. No CLI, tokens or network required."""
from contextlib import redirect_stdout
import io
import json
import os
from pathlib import Path
import subprocess
import sys
import unittest
from unittest.mock import MagicMock, patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import check_agent_access as proof


SUBSCRIPTION = "00000000-0000-0000-0000-000000000002"
MACHINE = (f"/subscriptions/{SUBSCRIPTION}/resourceGroups/SEIR-ARC-RG"
           "/providers/Microsoft.HybridCompute/machines/seir-crosscloud-01")
ARM_DENIED = b'{"error":{"code":"AuthorizationFailed","message":"PRIVATE"}}'
BLOB_DENIED = b"<Error><Code>AuthorizationPermissionMismatch</Code></Error>"


def response(status, body):
    result = MagicMock()
    result.__enter__.return_value = result
    result.status = status
    result.read.side_effect = io.BytesIO(body).read
    return result


def denied():
    return [response(403, code) for code in (ARM_DENIED, ARM_DENIED, BLOB_DENIED, BLOB_DENIED)]


class WorkloadProof(unittest.TestCase):
    def setUp(self):
        cli = patch.object(proof.subprocess, "check_output", return_value="PRIVATE")
        https = patch.object(proof.http.client, "HTTPSConnection")
        self.cli = cli.start()
        self.https = https.start()
        self.addCleanup(https.stop)
        self.addCleanup(cli.stop)

    def run_proof(self, agent, state, replies, expect_failure=False):
        output = io.StringIO()
        env = {"AGENT": agent, "EXPECTED": state, "SUBSCRIPTION_ID": SUBSCRIPTION}
        self.https.return_value.getresponse.side_effect = replies
        with patch.dict(os.environ, env), redirect_stdout(output):
            if expect_failure:
                with self.assertRaises(SystemExit) as error:
                    proof.main()
                self.assertNotIn("PRIVATE", str(error.exception))
            else:
                proof.main()
        self.assertNotIn("PRIVATE", output.getvalue())
        return output.getvalue()

    def test_matrix(self):
        for agent in ("r2d2", "c3po"):
            for state in ("granted", "revoked"):
                with self.subTest(agent=agent, state=state):
                    self.https.reset_mock()
                    self.cli.reset_mock()
                    inventory = agent == "r2d2" and state == "granted"
                    document = agent == "c3po" and state == "granted"
                    results = denied()
                    if document:
                        results[2] = response(200, (proof.EVIDENCE / "probe.txt").read_bytes())
                    if inventory:
                        results[3] = response(200, (proof.EVIDENCE / "inventory.json").read_bytes())
                    output = self.run_proof(agent, state, results)
                    self.assertEqual(output.count("PASS"), 4)
                    self.assertIn("Arc machine expected 403", output)
                    self.assertIn("Arc child run commands expected 403", output)
                    self.assertIn(f"Private blob expected {200 if document else 403}", output)
                    self.assertIn(f"Inventory blob expected {200 if inventory else 403}", output)
                    self.assertEqual(output.count("fixture SHA-256 verified"), int(state == "granted"))
                    self.assertEqual(self.cli.call_count, 2)
                    for call in self.cli.call_args_list:
                        self.assertNotIn("--subscription", call.args[0])
                        self.assertEqual(call.kwargs["stderr"], subprocess.DEVNULL)
                    calls = self.https.return_value.request.call_args_list
                    self.assertEqual([call.args[0] for call in calls], ["GET"] * 4)
                    self.assertEqual([call.args[1] for call in calls], [
                        MACHINE + proof.API, MACHINE + "/runCommands" + proof.API,
                        "/seir-evidence/probe.txt", "/seir-inventory/inventory.json",
                    ])
                    for call in calls[2:]:
                        self.assertTrue(call.kwargs["headers"]["x-ms-date"].endswith(" GMT"))

    def test_synthetic_inventory_has_only_sample_fields(self):
        self.assertEqual(json.loads((proof.EVIDENCE / "inventory.json").read_bytes()), {
            "synthetic": True, "asset": "sample-01", "os_family": "Windows",
        })

    def test_denied_read_must_have_expected_code(self):
        for arm, blob in [
            (b'{"error":{"code":"PRIVATE"}}', BLOB_DENIED),
            (ARM_DENIED, b"<Error><Code>AuthenticationFailed</Code></Error>"),
            (b"PRIVATE", BLOB_DENIED),
            (ARM_DENIED, b"PRIVATE"),
        ]:
            replies = [response(403, arm), response(403, ARM_DENIED),
                       response(403, blob), response(403, BLOB_DENIED)]
            self.run_proof("r2d2", "revoked", replies, expect_failure=True)

    def test_data_mismatch(self):
        document = (proof.EVIDENCE / "probe.txt").read_bytes()
        inventory = (proof.EVIDENCE / "inventory.json").read_bytes()
        for agent, target, wrong in [
            ("c3po", 2, document + b"PRIVATE"), ("r2d2", 3, inventory + b"PRIVATE"),
            ("c3po", 2, inventory), ("r2d2", 3, document),
        ]:
            replies = denied()
            replies[target] = response(200, wrong)
            self.run_proof(agent, "granted", replies, expect_failure=True)

    def test_granted_identity_cannot_read_arc_or_sibling_container(self):
        for agent, allowed, fixture in [("r2d2", 3, "inventory.json"), ("c3po", 2, "probe.txt")]:
            for index in set(range(4)) - {allowed}:
                replies = denied()
                replies[allowed] = response(200, (proof.EVIDENCE / fixture).read_bytes())
                replies[index] = response(200, b"PRIVATE")
                output = self.run_proof(agent, "granted", replies, expect_failure=True)
                self.assertEqual(output.count("PASS"), 3)
                replies[index].read.assert_not_called()

    def test_no_redirect_or_body_read_on_unexpected_status(self):
        for status in (200, 302, 401, 404, 500):
            self.https.reset_mock()
            child = response(status, b"PRIVATE")
            child.headers = {"Location": "https://example.org/"}
            replies = denied()
            replies[1] = child
            self.run_proof("c3po", "revoked", replies, expect_failure=True)
            child.read.assert_not_called()
            self.assertEqual(self.https.call_count, 4)

    def test_token_failure_aborts_before_requests(self):
        for failure in ("", subprocess.CalledProcessError(1, "PRIVATE")):
            self.cli.side_effect = [failure]
            self.run_proof("r2d2", "revoked", [], expect_failure=True)
        self.https.assert_not_called()

    def test_invalid_target_aborts_before_authentication(self):
        self.run_proof("PRIVATE", "granted", [], expect_failure=True)
        self.run_proof("c3po", "PRIVATE", [], expect_failure=True)
        self.cli.assert_not_called()


if __name__ == "__main__":
    unittest.main()
