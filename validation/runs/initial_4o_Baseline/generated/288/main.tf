provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "example_bucket" {
  bucket = "example-bucket-123456789"
  acl    = "private"

  # Enable versioning
  versioning {
    enabled = true
  }

  # Configure bucket logging
  logging {
    target_bucket = aws_s3_bucket.example_bucket_logs.bucket
    target_prefix = "log/"
  }
}

resource "aws_s3_bucket" "example_bucket_logs" {
  bucket = "example-bucket-logs-123456789"
  acl    = "private"
}

resource "aws_s3_bucket_payment_configuration" "example_payment_configuration" {
  bucket = aws_s3_bucket.example_bucket.id

  payer = "BucketOwner"
}