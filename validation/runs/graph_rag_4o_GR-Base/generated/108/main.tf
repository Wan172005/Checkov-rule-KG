provider "aws" {
  region = "us-east-1"
}

# S3 Bucket for Terraform State Management
resource "aws_s3_bucket" "terraform_state" {
  bucket = "terraform-state-management-bucket"

  # Prevent accidental deletion
  force_destroy = false

  # Enable versioning
  versioning {
    enabled = true
  }

  # Server-side encryption using AES256
  server_side_encryption_configuration {
    rule {
      apply_server_side_encryption_by_default {
        sse_algorithm = "AES256"
      }
    }
  }

  # Block public access
  public_access_block_configuration {
    block_public_acls   = true
    block_public_policy = true
    ignore_public_acls  = true
    restrict_public_buckets = true
  }

  tags = {
    Name        = "Terraform State Bucket"
    Environment = "Production"
  }
}

# DynamoDB Table for Terraform Locking
resource "aws_dynamodb_table" "terraform_lock" {
  name           = "terraform-lock-table"
  billing_mode   = "PAY_PER_REQUEST"
  hash_key       = "LockID"

  attribute {
    name = "LockID"
    type = "S"
  }

  tags = {
    Name        = "Terraform Lock Table"
    Environment = "Production"
  }
}