terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  required_version = ">= 1.3.0"
}

provider "aws" {
  region = "us-east-1"
}

# Create an S3 bucket with a specific name
resource "aws_s3_bucket" "example" {
  bucket = "my-specific-s3-bucket"

  tags = {
    Name        = "My S3 Bucket"
    Environment = "Production"
  }
}

# Configure S3 bucket ownership controls
resource "aws_s3_bucket_ownership_controls" "example" {
  bucket = aws_s3_bucket.example.id

  rule {
    object_ownership = "BucketOwnerPreferred"
  }
}

# Define an S3 bucket ACL that depends on ownership controls
resource "aws_s3_bucket_acl" "example" {
  depends_on = [aws_s3_bucket_ownership_controls.example]

  bucket = aws_s3_bucket.example.id
  acl    = "private"
}