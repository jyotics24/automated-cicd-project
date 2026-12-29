
# Configure S3 as the remote Terraform state backend.
terraform {
  backend "s3" {
    bucket  = "automated-cicd-tfstate-005499952246"
    key     = "infrastructure/terraform.tfstate"
    region  = "ap-south-1"
    profile = "cicd-terraform-user"
    encrypt = true

    # Enable native S3 state locking.
    use_lockfile = true
  }
}
