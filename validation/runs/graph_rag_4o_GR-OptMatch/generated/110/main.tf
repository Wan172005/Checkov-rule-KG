provider "aws" {
  region = "us-east-1"
}

# Create the source bucket "a"
resource "aws_s3_bucket" "source_bucket" {
  bucket = "a"

  tags = {
    Name        = "Source Bucket"
    Environment = "Production"
  }
}

# Set ACL for the source bucket "a"
resource "aws_s3_bucket_acl" "source_bucket_acl" {
  bucket = aws_s3_bucket.source_bucket.id
  acl    = "private"
}

# Configure logging for the source bucket "a"
resource "aws_s3_bucket_logging" "source_bucket_logging" {
  bucket        = aws_s3_bucket.source_bucket.id
  target_bucket = "logging-680235478471"
  target_prefix = "log/"
}