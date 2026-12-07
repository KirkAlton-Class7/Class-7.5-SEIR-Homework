# HCL contracts and examples

The examples show individual blocks and their relationships. Reuse the target root’s provider pins, labels and already-declared resources. The keys below describe particular interfaces, not a mandatory organization-wide schema.

## Names and ownership

| Identifier | Typical form | Own it in |
|---|---|---|
| Terraform address | `aws_vpc.main`, `aws_subnet.tier["private"]` | The resource block and a stable key in its input map. |
| Input, local, output, object field | `expected_aws_account_id`, `name_prefix`, `private_ip` | The narrowest appropriate interface. Preserve existing names and types. |
| Physical cloud name | Lowercase hyphenated `<app>-<env>-<purpose>`; add a suffix or region when the actual naming/uniqueness contract needs it | Derive reused names in locals. Respect service length, character and uniqueness requirements. |
| External identity | Fixed VM, group, permission-set or domain name | Preserve the published string, case and scope. A checker, directory or application may depend on it. |
| AWS tags | String keys and values. Common examples are `Application`, `Environment`, `ManagedBy`; service-specific examples include `Name`, `Component`, `Tier`, `Lab` and `Project` | Provider defaults for global values; per-resource maps for differing values. Preserve tag spelling and case, especially for IAM conditions. |

The source normalizes `app = lower(var.app)` and `env = lower(var.env)`, then derives `name_prefix = "${local.app}-${local.env}"`. Some workloads append a stable `random_string` result or a distinct bucket suffix. Keep already-provisioned suffix resources at the same address. Omit a suffix where the physical name is fixed or uniqueness is already satisfied.

## Input contracts

Use a scalar for one choice, an object for a fixed record, and a map of consistently shaped records when the caller controls the inventory. Put a fixed workload topology directly in locals if callers do not need to supply it. Use a list or tuple for meaningful ordering and a set for unique, unordered values. Match an existing public interface before changing its shape.

For new typed variables, prefer type, optional default, description, then validation, with closely related variables under one topic. Other Armageddon files put the description first; follow the existing file on small edits. Omit a default for required environment values. A `null`, empty string and omitted value can select different provider behavior.

```hcl
variable "expected_aws_account_id" {
  type        = string
  description = "AWS account permitted to receive the workload resources."

  validation {
    condition     = can(regex("^[0-9]{12}$", var.expected_aws_account_id))
    error_message = "Supply the 12-digit workload account ID."
  }
}
```

A source example with a fixed schema is `health_chart_public_base_urls`, an `object({ tokyo = string, sao_paulo = string })`. Both origins are required, must be distinct and are validated as public HTTPS origins. Those field names belong to that deployment. For a variable number of regions, use a map keyed by logical region if the task calls for a new interface.

## Keyed resource and output schema

In the three-tier network, locals own a map keyed by `public`, `private` and `data`. Each value has a `cidr` string and an `internet_egress` string. Direct references carry the same key through subnets, route tables and their associations. This shortened example assumes a VPC named `main` and an existing `var.vpc_cidr`.

```hcl
# ================================================================
# SHARED LOCALS
# ================================================================

locals {
  subnets = {
    private = {
      cidr            = cidrsubnet(var.vpc_cidr, 8, 11)
      internet_egress = "nat"
    }
    data = {
      cidr            = cidrsubnet(var.vpc_cidr, 8, 21)
      internet_egress = "none"
    }
  }
}
```

```hcl
resource "aws_subnet" "tier" {
  for_each = local.subnets

  vpc_id     = aws_vpc.main.id
  cidr_block = each.value.cidr

  tags = {
    Name           = "${local.name_prefix}-subnet-${each.key}"
    Tier           = each.key
    InternetEgress = each.value.internet_egress
  }
}
```

```hcl
output "network" {
  description = "VPC ID and subnet IDs by tier for configuring downstream services."
  value = {
    vpc_id = aws_vpc.main.id
    subnets = {
      for tier, subnet in aws_subnet.tier : tier => {
        id   = subnet.id
        cidr = subnet.cidr_block
      }
    }
  }
}
```

The output contract here is an object with a string `vpc_id` and keyed `subnets` records containing string `id` and `cidr`. Extend this shape with route-table IDs only when a consumer needs them. If an existing consumer calls `terraform output -raw vpc_id`, retain its scalar output. A nested object changes that CLI contract. Use concise descriptions that say what the caller can do with the result.

## Tags and policy documents

The SEIR AWS root defines `common_tags` and derives `instance_tags` as a map keyed by `app` and `control`. Both records contain `Name`, `Application`, `Environment` and `Project`. The app uses `Project=BalericaBank`; the comparison instance uses `Project=OtherProject`. Each instance and its root volume consume the same `each.value`. If defaults propagate an authorization tag to other resources, the effective access boundary can change.

Use native `jsonencode` for a straightforward policy expressed in HCL. Reuse the root’s `aws_iam_policy_document` approach where it already composes statements or conditions. Preserve Sid, Effect, actions, resource ARNs and the full condition map when translating an existing JSON template. Derive ARNs from resource attributes or the actual partition, region and account where appropriate. Test both the allowed target and the control.

## Configuration at a consumer boundary

Lab 12d Plus uses `list(string)` with an empty default for optional recipients and `map(string)` for region-keyed state keys. Its `health_chart_context` local is a separate, versioned payload for a running application. It includes a schema version, service and ownership metadata, and an assets collection with region, VPC, load balancer and database-role fields. Keep field names and value types stable for such consumers. When order matters in the serialized payload, iterate sorted keys. Use `try` for documented optional or older remote-output fields. Let a missing required field surface as a contract error. Introduce a payload schema or schema version only when an actual consumer needs one.
