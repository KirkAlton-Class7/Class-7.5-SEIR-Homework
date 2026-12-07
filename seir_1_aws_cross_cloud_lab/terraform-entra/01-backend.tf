# ================================================================
# TENANT IDENTITY STATE
# ================================================================

terraform {
  backend "gcs" {
    bucket = "kirkdevsecops-terraform-state"
    prefix = "class-7-5/seir_1_aws_cross_cloud_lab/entra"
  }
}
