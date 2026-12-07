# ================================================================
# TERRAFORM BACKEND
# ================================================================

terraform {
  backend "gcs" {
    bucket = "kirkdevsecops-terraform-state"
    prefix = "class-7-5/seir_1_cross_cloud_iam_lab"
  }
}
