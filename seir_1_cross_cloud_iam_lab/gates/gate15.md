# Gate 15 — Verify and close

The [active-workload check](../reports/phase-2/bam-active.json) was captured before the temporary grants and federation were removed. Preserve that evidence alongside the [scorecard](../reports/phase-2/bam-scorecard.md). For this lab run, use the staged mode after Gate 11 while the two identities and private containers still exist. Match the login flag to Han's actual access state.

```sh
python3 gates/verify_phase_2_gates.py --login revoked --staged-agents --report reports/phase-2/final.json
```

For a future live workload test with both grants enabled, use `--agents --expected-grants both` in place of `--staged-agents` and save a separate report. The checker reads the selected state outputs, Graph, Azure assignments and federation credentials. Run it with the same active tenant and subscription as the Terraform providers. A missing deployment or failed API call is an incomplete run. Capture the JSON and terminal output. Record MFA evaluation, the RDP access sequence and the independent workload test results separately. Store redacted captures in evidence/phase-2. Never commit tokens, saved plans, secrets or enrollment images.

After evidence collection revoke grants, disable workload trust, remove fixtures and disposable identities, remove the optional RDP client and return the server to its prior power state. Remove the pilot policy only after revoking access. Check that Phase 1 group membership and revoked grants retain their original values. Mark unresolved tests pending.
