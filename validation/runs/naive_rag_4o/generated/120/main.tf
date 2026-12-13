terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

# Create an S3 bucket
resource "aws_s3_bucket" "example_bucket" {
  bucket = "my-unique-bucket-name"
  acl    = "private"

  tags = {
    Name        = "ExampleBucket"
    Environment = "Production"
  }
}

# Configure ownership controls for the S3 bucket
resource "aws_s3_bucket_ownership_controls" "example_ownership_controls" {
  bucket = aws_s3_bucket.example_bucket.id

  rule {
    object_ownership = "BucketOwnerPreferred"
  }
}

# Define an ACL for the S3 bucket
resource "aws_s3_bucket_acl" "example_acl" {
  bucket = aws_s3_bucket.example_bucket.id
  acl    = "private"

  depends_on = [
    aws_s3_bucket_ownership_controls.example_ownership_controls
  ]
}