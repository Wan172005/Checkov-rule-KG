terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

# Create a KMS Key
resource "aws_kms_key" "example_kms" {
  description             = "KMS key for S3 bucket encryption"
  deletion_window_in_days = 10
}

# Create an S3 Bucket
resource "aws_s3_bucket" "example_bucket" {
  bucket = "example-bucket-name" # Replace with your desired bucket name
}

# Configure Server-Side Encryption for the S3 Bucket
resource "aws_s3_bucket_server_side_encryption_configuration" "example_encryption" {
  bucket = aws_s3_bucket.example_bucket.id

  rule {
    apply_server_side_encryption_by_default {
      kms_master_key_id = aws_kms_key.example_kms.arn
      sse_algorithm     = "aws:kms"
    }
  }
}