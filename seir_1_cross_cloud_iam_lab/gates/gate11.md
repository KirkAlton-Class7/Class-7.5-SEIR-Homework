# Gate 11 — Prove cross-cloud SSO

Start the existing server for this test. Check the current workstation /32, Arc connection and extension. Recreate the optional Windows client using the [infrastructure instructions](../terraform/README.md). Update its hosts entry using the current private address. Follow the [web-account RDP steps](gate5.md#gate-59--choose-the-rdp-authentication-method) as Han Solo. Use a client supporting strong authentication. Record any MFA challenge or existing MFA claim and whether the session was reused.

Run each row in order. Apply changes in terraform-entra. Sign out completely, allow propagation and use a fresh connection each time. Keep MFA enabled.

| enable_login | rdp_member | Expected | Verifier mode |
|---|---|---|---|
| false | true | Denied | revoked |
| true | true | Standard login | granted |
| true | false | Denied | removed |
| true | true | Standard login restored | granted |
| false | true | Denied | revoked |

Run `python3 gates/verify_phase_2_gates.py --login granted --report reports/phase-2/granted.json` with the corresponding mode and a distinct filename per row. These modes assume the example single pilot. In successful sessions capture `hostname`, `whoami /user`, `whoami /groups` and `net session`. Record the MFA evaluation for the RDP application. Correlate failures with server AAD 1250, Security 4625 and the machine-scoped assignment. [Gate 12](gate12.md)
