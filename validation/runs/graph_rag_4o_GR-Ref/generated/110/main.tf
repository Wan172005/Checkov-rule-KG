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

# Set private ACL for the source bucket
resource "aws_s3_bucket_acl" "source_bucket_acl" {
  bucket = aws_s3_bucket.source_bucket.id
  acl    = "private"
}

# Reference the target bucket "logging-680235478471"
resource "aws_s3_bucket" "target_bucket" {
  bucket = "logging-680235478471"

  tags = {
    Name        = "Logging Bucket"
    Environment = "Production"
  }
}

# Set log-delivery-write ACL for the target bucket
resource "aws_s3_bucket_acl" "target_bucket_acl" {
  bucket = aws_s3_bucket.target_bucket.id
  acl    = "log-delivery-write"
}

# Configure logging for the source bucket
resource "aws_s3_bucket_logging" "source_bucket_logging" {
  bucket        = aws_s3_bucket.source_bucket.id
  target_bucket = aws_s3_bucket.target_bucket.id
  target_prefix = "log/"
}