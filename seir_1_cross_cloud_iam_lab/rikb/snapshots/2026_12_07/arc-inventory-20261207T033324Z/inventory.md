# Arc lab teardown inventory

A read-only inventory on December 6, 2026 (America/Chicago) found no deployed Arc lab resources requiring teardown within the following scope.

| Surface | Selection | Observation |
|---|---|---|
| GCS state | All object names under `gs://kirkdevsecops-terraform-state/class-7-5/seir_1_cross_cloud_iam_lab/` | Recursive listing matched zero current objects across workspace names. |
| Google Compute Engine | Active CLI project `kirk-devsecops-sandbox`, all zones | VM and disk lists filtered by `seir-crosscloud-01` returned empty. Firewall list filtered by `seir-allow-rdp` returned empty. |
| Azure Resource Manager | Visible subscriptions `devsecops-sandbox` and `kirk-devsecops` | Neither resource-group inventory included `SEIR-ARC-RG`. Arc machine queries across all resource groups returned zero machines named `seir-crosscloud-01`. |
| Microsoft Entra | Tenant for `kirkdevsecops.com` | Exact-name lookups returned zero devices named `seir-crosscloud-01` and zero groups named `SEIR_ARC_Users`. The test member `chewbacca@kirkdevsecops.com` existed at inventory time. The AWS lab created this member. Its ownership and retirement belong to the AWS lab. |

The checks used gcloud MCP, Azure MCP and read-only Azure CLI and Microsoft Graph queries. They used the state location and object names from `terraform/01-backend.tf` and `terraform/locals.tf`. Resources under other names, projects, tenants or subscriptions require separate ownership evidence. Historical gate completion remains unverified.
