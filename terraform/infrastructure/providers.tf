
# Define the required Terraform and AWS provider versions.
terraform {
  required_version = ">= 1.6.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

# Configure AWS to deploy infrastructure in Mumbai.
provider "aws" {
  region  = "ap-south-1"
  profile = "cicd-terraform-user"

  # Apply common tags to identify project resources.
  default_tags {
    tags = {
      Project   = "automated-cicd-project"
      ManagedBy = "Terraform"
    }
  }
}
