# Cross-cloud lab completion roadmap

The December 6 records show that the AWS workload was torn down and the Arc inventory found no deployed lab. All milestones below are planned. Check current prerequisites before choosing a lab.

**Choose the next session.** If the AWS organization owner clears IAM Identity Center enablement in us-west-2 and the switch to Entra as external identity source, start AWS and aim for the Gate 5 midpoint report. While that decision is on hold, leave AWS torn down and start Arc with a separate dedicated Entra member. Aim for a successful local-admin RDP session and hostname capture.

## AWS workforce identity

- [ ] **Gates 1–5.** Rebuild the foundation, use its fresh subnet and security group outputs for the workload, and verify the directory and Windows secure channel. Recreate the Entra application and test users, fetch fresh metadata, configure federation and verify portal sign-in. Save midpoint-report.json.
- [ ] **Gates 6–11.** Verify SCIM group and member propagation, application and control tags, and the operator permission-set assignment. In the operator session, capture the successful EC2 dry run on the application and authorization denial on the control. Save before-revocation.json while access still works.
- [ ] **Gate 12.** Remove the operator from the Entra group, retain the group assignment and verify propagation. Capture loss of the role on fresh sign-in. Save after-revocation.json and collect evidence for manual checker results before teardown.

[Deployment record and gate instructions](../../seir_1_aws_cross_cloud_lab/README.md) · [Rebuild guide](../../seir_1_aws_cross_cloud_lab/deployments/us-west-2/README.md)

## GCP Windows Server and Azure Arc

- [ ] **Gates 1–4.** Prepare a Windows RDP client. Deploy the VM and capture local-admin login, Windows version and actual hostname. Verify Arc connectivity, managed identity, login extension, device join and test user. Save reports/midpoint-report.json.
- [ ] **Gates 5–6.** Test the direct machine-scoped login role, then remove it and retest. Grant the role to the group and capture allowed, denied and restored fresh sessions as membership changes.
- [ ] **Gate 7.** Retain group membership and remove the group's machine-scoped login role. Confirm TCP 3389 remains reachable and capture denial on fresh sign-in. Save reports/final_all_gates_report.json, both checker outputs, scoreboard and gate screenshots, completed notes and the PowerShell troubleshooting record before teardown.

[Deployment record and gate instructions](../../seir_1_cross_cloud_iam_lab/README.md) · [Submission requirements](../../seir_1_cross_cloud_iam_lab/gates/readme.md)
