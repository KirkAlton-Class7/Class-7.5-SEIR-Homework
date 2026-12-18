# Gate 10 — Prove MFA enforcement

With login disabled, set `mfa_mode = "report_only"`, plan and apply in terraform-entra. Verify the policy targets only pilot users and their group, includes all applications and requires MFA. Individual targeting keeps MFA active through membership removal. Review What If and fresh sign-in logs for the pilot and an unrelated administrator. Confirm no unintended users are affected.

Run `python3 gates/verify_phase_2_gates.py --login report-only --report reports/phase-2/han-report-only.json`. Confirm the targeted IDs, client types, application coverage and grant control. A pass checks configuration only.

After confirming license assignment, enrollment and emergency access, change the mode to `enabled` and review the plan again. Expect one in-place policy state update. Keep `enable_login = false`. After applying, run `python3 gates/verify_phase_2_gates.py --login revoked --report reports/phase-2/han-mfa-enabled.json`. The revoked mode checks that VM access is absent while the MFA policy is enabled.

## Two fresh sign-ins

Keep the administrator session open in a regular window. Use [My Apps](https://myapps.microsoft.com/) for both attempts as `hansolo@kirkdevsecops.com` with the password chosen at first sign-in.

1. Start a fresh InPrivate session. Stop at the empty verification-code prompt. Capture the prompt with the pilot name visible and no password, code or QR image. Cancel if offered, or leave the challenge unanswered until it expires. Record the time and any interruption message. Closing a window alone does not establish denial.
2. Close the pilot's private windows. Open a fresh InPrivate session and complete the challenge with the current authenticator code. Capture the signed-in account menu on My Apps. An empty application list is fine.
3. Review [Entra sign-in logs](https://learn.microsoft.com/en-us/entra/identity/authentication/howto-mfa-reporting) for the matching interactive attempts. Check Conditional Access for SEIR-Require-MFA, Authentication Details for an incomplete challenge and a successful OATH verification code, and each UTC timestamp. Allow for log aggregation. A previously satisfied claim does not demonstrate fresh code entry.

Store only redacted evidence. If either outcome is missing, leave that check open.

If the pilot is blocked, revoke login first, then revert only this policy to report-only from an unaffected administrative session. Keep existing tenant protections active. [Gate 11](gate11.md)
