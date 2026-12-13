provider "aws" {
  region = "us-east-1"
}

# Main S3 bucket for storing data
resource "aws_s3_bucket" "data_bucket" {
  bucket = "my-data-bucket"

  tags = {
    Name        = "Data Bucket"
    Environment = "production"
  }
}

# ACL for the main S3 bucket
resource "aws_s3_bucket_acl" "data_bucket_acl" {
  bucket = aws_s3_bucket.data_bucket.id
  acl    = "private"
}

# S3 bucket for storing access logs
resource "aws_s3_bucket" "log_bucket" {
  bucket = "my-log-bucket"

  tags = {
    Name        = "Log Bucket"
    Environment = "production"
  }
}

# ACL for the log bucket
resource "aws_s3_bucket_acl" "log_bucket_acl" {
  bucket = aws_s3_bucket.log_bucket.id
  acl    = "log-delivery-write"
}

# Configure server access logging for the main bucket
resource "aws_s3_bucket_logging" "data_bucket_logging" {
  bucket        = aws_s3_bucket.data_bucket.id
  target_bucket = aws_s3_bucket.log_bucket.id
  target_prefix = "logs/"
}