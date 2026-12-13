# Provider configuration
provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

# S3 Bucket 1: General-purpose bucket
resource "aws_s3_bucket" "bucket_1" {
  bucket = "my-general-purpose-bucket-12345" # Ensure a unique bucket name
  acl    = "private" # Default ACL for the bucket
  tags = {
    Name        = "General Purpose Bucket"
    Environment = "Production"
  }
}

# S3 Bucket 2: Logging bucket
resource "aws_s3_bucket" "bucket_2" {
  bucket = "my-logging-bucket-12345" # Ensure a unique bucket name
  acl    = "log-delivery-write" # ACL to allow log delivery writes
  tags = {
    Name        = "Logging Bucket"
    Environment = "Production"
  }
}

# Access Control for Bucket 1: Set to private
resource "aws_s3_bucket_acl" "bucket_1_acl" {
  bucket = aws_s3_bucket.bucket_1.id
  acl    = "private"
}

# Access Control for Bucket 2: Allow log delivery writes
resource "aws_s3_bucket_acl" "bucket_2_acl" {
  bucket = aws_s3_bucket.bucket_2.id
  acl    = "log-delivery-write"
}

# Logging Configuration for Bucket 1
resource "aws_s3_bucket_logging" "bucket_1_logging" {
  bucket        = aws_s3_bucket.bucket_1.id
  target_bucket = aws_s3_bucket.bucket_2.id
  target_prefix = "logs/" # Prefix for log files
}