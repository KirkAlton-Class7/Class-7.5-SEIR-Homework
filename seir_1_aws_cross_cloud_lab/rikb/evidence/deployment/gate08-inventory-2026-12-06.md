# AWS Gate 8 inventory · December 6, 2026

AWS MCP inspected account `167140820103`. Regional observations cover `us-west-2`; the S3 bucket inventory covers the account. The Resource Groups Tagging API returned 22 records for the lab and control project filters. EC2 metadata directly confirmed both instances and their root volumes. These observations document estate ownership before the operator permission-set tests.

| Resource | ID | Project | Application | Environment |
|---|---|---|---|---|
| BALBANK-APP01 | `i-0bb7639a979553d7d` | BalericaBank | BalericaLegacyBank | SEIR |
| Application root volume | `vol-075ace9b54a8e594c` | BalericaBank | BalericaLegacyBank | SEIR |
| NOT-BALERICA-TEST01 | `i-08e5db93cff470954` | OtherProject | ControlResource | SEIR |
| Control root volume | `vol-05e9664e8a95dad95` | OtherProject | ControlResource | SEIR |

## Network ownership

Two VPCs were visible. Both lab instances occupy the dedicated `10.75.0.0/16` VPC `vpc-0d21ecf3836a5061a`, primary private subnet `subnet-0adc8995d846d7a65` and workload security group `sg-01aab4339a4970c6e`. Its secondary subnet is `subnet-0b77e594a51282af0`. Both subnets, the workload security group, the dedicated route table and all four VPC endpoints had the Balerica project, application and environment tags. The account’s default VPC is outside the workload boundary. The Managed AD directory `d-9266301cb9` also appeared in the Balerica tag search.

## Additional services

| Service | Metadata observations | Lab classification |
|---|---|---|
| RDS | 0 DB instances and 0 DB clusters | No candidates in the workload region |
| DynamoDB | 1 table | No Balerica or BALBANK name match or Balerica project tag result |
| Lambda | 0 functions | No candidates in the workload region |
| Secrets Manager | 0 listed secrets | No candidates in the workload region |
| S3 | 7 buckets in the account, of which 5 had no tags and 2 had other tags | Zero Balerica or BALBANK name matches and zero Balerica project or application tag matches |

The regional checks used service list/describe APIs and the project tag filter. The S3 check used ListBuckets and GetBucketTagging. No data-plane resource contents were inspected. An untagged resource with an unrelated name cannot be attributed to the lab from this metadata alone. The inventory did not modify any resource or tag. [Gate 8 evidence requirements](../../../gates/gate08.md#student-deliverables)
