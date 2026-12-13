provider "aws" {
  region = "us-east-1"
}

# Create the primary S3 bucket
resource "aws_s3_bucket" "primary_bucket" {
  bucket = "my-primary-bucket"
}

# Set ACL for the primary bucket
resource "aws_s3_bucket_acl" "primary_bucket_acl" {
  bucket = aws_s3_bucket.primary_bucket.id
  acl    = "private"
}

# Create the logging S3 bucket
resource "aws_s3_bucket" "logging_bucket" {
  bucket = "my-logging-bucket"
}

# Set ACL for the logging bucket
resource "aws_s3_bucket_acl" "logging_bucket_acl" {
  bucket = aws_s3_bucket.logging_bucket.id
  acl    = "log-delivery-write"
}

# Configure server access logging for the primary bucket
resource "aws_s3_bucket_logging" "primary_bucket_logging" {
  bucket        = aws_s3_bucket.primary_bucket.id
  target_bucket = aws_s3_bucket.logging_bucket.id
  target_prefix = "logs/"
}