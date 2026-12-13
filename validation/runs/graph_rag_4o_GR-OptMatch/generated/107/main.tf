terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1" # Specify a valid AWS region
}

resource "aws_s3_bucket" "sample" {
  bucket = "sample"
  acl    = "private" # Set the bucket ACL to private for security
}

resource "aws_s3_bucket_versioning" "sample_versioning" {
  bucket = aws_s3_bucket.sample.id

  versioning_configuration {
    status = "Enabled"
  }

  expected_bucket_owner = "123456789012" # Ensure ownership consistency
}