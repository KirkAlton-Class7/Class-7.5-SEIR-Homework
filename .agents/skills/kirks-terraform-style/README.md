# Kirk’s Terraform Style

[![Terraform - infrastructure as code](https://img.shields.io/badge/Terraform-infrastructure%20as%20code-844FBA?logo=terraform&logoColor=white)](https://developer.hashicorp.com/terraform)

Use `$kirks-terraform-style` when writing, extending or reviewing a Terraform root in the style of Kirk’s Armageddon labs. The skill covers numbered service files, shared naming and tags, typed inputs, stable resource keys, and outputs that operators can use from the CLI.

## Use it in a chat

Open the target project and give the agent the root directory, the change you want, and any interfaces a caller depends on.

> Use $kirks-terraform-style on the AWS lab. Review how the application and control instance tags flow into the operator policy. Keep the existing resource addresses and CLI outputs.

For a new root, specify the provider, deployment boundary and naming requirements. For a review, identify the consumer whose behavior matters, such as a checker, a downstream module or a script that reads a scalar output.

## Reference

| When you need to decide | Read |
|---|---|
| Where a service belongs and how to approach a refactor | [Agent instructions](SKILL.md) |
| Who owns a name or tag, which fields belong in an input object, or how keys reach an output | [HCL contracts and examples](references/hcl-contracts.md) |
| How to preserve state addresses, use provider aliases, or verify a change | [Operational patterns and source evidence](references/operations.md) |

The source sample covers eight AWS lab roots. For Azure and Google Cloud, apply the file and interface conventions alongside each provider’s resource and access requirements.
