# Balerica Bank workforce identity

From the lab root, copy `terraform/terraform-tfvars.example` to `terraform/terraform.tfvars` and fill in your environment. Authenticate to the workload providers and supply Google application-default credentials with access to the GCS state bucket. Each lab has its own state prefix. Check existing resources and import any you intend Terraform to own before applying. Use `init -reconfigure` to select this lab's prefix from an older initialized checkout.

```sh
terraform -chdir=terraform init -reconfigure
terraform -chdir=terraform validate
terraform -chdir=terraform plan -out=lab.plan
terraform -chdir=terraform apply lab.plan
```

Keep local settings, plans, passwords, tokens, federation secrets and unredacted identity exports out of Git. Save actual gate evidence as you work.

The copied gate guides preserve instructor example domains, regions and account IDs. Substitute your verified values in every command. Run `terraform -chdir=terraform test` for the mock plan checks.

## Execution order

1. Before planning, identify a default-tenancy VPC and two private subnets in distinct AZs. Verify routes and security groups for AD DNS, domain traffic and Systems Manager HTTPS. Supply an existing EC2 key pair and an instance profile containing BalericaLegacyBankEC2Role with AmazonSSMManagedInstanceCore and AmazonSSMDirectoryServiceAccess. Confirm the CLI workload account matches target_account_id. Supply TF_VAR_directory_password through your secret manager. Terraform state and saved plans can contain this password. Keep enable_operator false initially. [Gate 1 network checks](gates/gate01.md) · [Gate 2 prerequisites](gates/gate02.md)
2. Apply the foundation. Terraform creates a Standard directory, two private EC2 instances and an SSM domain join for the application instance. Wait for the association to succeed and verify the secure channel inside Windows. Capture the directory ID, DNS IPs and actual Windows hostname. [Gate 2 evidence](gates/gate02.md)
3. In the intended management account or delegated environment, inspect the existing IAM Identity Center organization instance and its identity source. Changing an existing identity source affects other workforce users. Use the designated class instance. [Gate 3](gates/gate03.md)
4. Configure the Entra enterprise application and exchange SAML metadata. Confirm sign-in. Run the midpoint checker with your regions. [Gate 4](gates/gate04.md) · [Gate 5](gates/gate05.md) · [Midpoint checker](gates/1-5GatesChecker.py)
5. Configure SCIM with the instance's endpoint and token. Provision the test user, then the three workforce groups. Verify the actual synchronized operator group in AWS. Use chewbacca@kirkdevsecops.com for the lab member after confirming it exists. [Gate 6](gates/gate06.md) · [Gate 7](gates/gate07.md)
6. Verify project and environment tags on both instances and their volumes. Inspect any pre-existing lab-owned resources listed in Gate 8. Set enable_operator to true, supply identity_center_profile if administration requires a separate profile, and repeat plan/apply. Terraform provisions the scoped policy, permission set and group assignment. Skip duplicate create commands for these Terraform-owned objects. [Gate 8](gates/gate08.md) · [Gate 9](gates/gate09.md)
7. Sign in with the operator SSO profile. Record the allowed target and denied control using EC2 dry runs. Then remove the test user's operator membership in Entra, wait for SCIM, refresh the session and verify revocation. Keep the permission set and group assignment for the final checker. [Gate 10](gates/gate10.md) · [Gate 11](gates/gate11.md) · [Gate 12](gates/gate12.md)

```sh
python3 gates/Final_All_Gates_Checker.py --aws-region "$AWS_REGION" --sso-region "$SSO_REGION" --user-upn chewbacca@kirkdevsecops.com --operator-profile "$OPERATOR_PROFILE" --report before-revocation.json
python3 gates/Final_All_Gates_Checker.py --aws-region "$AWS_REGION" --sso-region "$SSO_REGION" --user-upn chewbacca@kirkdevsecops.com --expect-revoked --report after-revocation.json
```

Run the first command before revocation and the second afterward. Set both region variables and the operator profile to the actual values. Preserve the evidence and check the [submission requirements](gates/readme.md). Managed AD and EC2 incur charges while provisioned. Review a destroy plan after grading and remove only lab-owned federation objects and tokens.
