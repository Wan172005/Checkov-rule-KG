provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

resource "aws_s3_bucket_public_access_block" "pike_public_access_block" {
  bucket                  = "pike-680235478471" # Existing bucket name
  block_public_acls       = true
  block_public_policy     = true
  restrict_public_buckets = true
}