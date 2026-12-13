provider "aws" {
  region = "us-east-1"
}

# Main S3 bucket where logging will be enabled
resource "aws_s3_bucket" "main_bucket" {
  bucket = "main-bucket-logging-example"

  tags = {
    Name        = "Main Bucket"
    Environment = "Production"
  }
}

# Set private ACL for the main bucket
resource "aws_s3_bucket_acl" "main_bucket_acl" {
  bucket = aws_s3_bucket.main_bucket.id
  acl    = "private"
}

# Logging S3 bucket where logs will be stored
resource "aws_s3_bucket" "log_bucket" {
  bucket = "log-bucket-logging-example"

  tags = {
    Name        = "Log Bucket"
    Environment = "Production"
  }
}

# Set log-delivery-write ACL for the logging bucket
resource "aws_s3_bucket_acl" "log_bucket_acl" {
  bucket = aws_s3_bucket.log_bucket.id
  acl    = "log-delivery-write"
}

# Configure logging for the main bucket
resource "aws_s3_bucket_logging" "main_bucket_logging" {
  bucket        = aws_s3_bucket.main_bucket.id
  target_bucket = aws_s3_bucket.log_bucket.id
  target_prefix = "log/"
}