
# Configure the AWS provider for the Mumbai region.
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

# Use the dedicated AWS CLI profile for this project.
provider "aws" {
  region  = "ap-south-1"
  profile = "cicd-terraform-user"
}

# Create an S3 bucket to store Terraform remote state.
resource "aws_s3_bucket" "terraform_state" {
  bucket = "automated-cicd-tfstate-005499952246"

  # Prevent accidental deletion of Terraform state.
  force_destroy = false

  tags = {
    Name        = "automated-cicd-terraform-state"
    Environment = "project"
    ManagedBy   = "Terraform"
  }
}

# Enable versioning to recover previous state versions.
resource "aws_s3_bucket_versioning" "terraform_state" {
  bucket = aws_s3_bucket.terraform_state.id

  versioning_configuration {
    status = "Enabled"
  }
}

# Enable server-side encryption for stored state files.
resource "aws_s3_bucket_server_side_encryption_configuration" "terraform_state" {
  bucket = aws_s3_bucket.terraform_state.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# Block public access to protect Terraform state.
resource "aws_s3_bucket_public_access_block" "terraform_state" {
  bucket = aws_s3_bucket.terraform_state.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}
