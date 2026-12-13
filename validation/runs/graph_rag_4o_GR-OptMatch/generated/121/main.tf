# Provider Configuration
provider "aws" {
  region = "us-east-1"
}

# S3 Bucket 1: Main bucket with private ACL
resource "aws_s3_bucket" "main_bucket" {
  bucket = "main-bucket-unique-name"
  tags = {
    Name        = "Main Bucket"
    Environment = "Production"
  }
}

resource "aws_s3_bucket_acl" "main_bucket_acl" {
  bucket = aws_s3_bucket.main_bucket.id
  acl    = "private"
}

# S3 Bucket 2: Log bucket with log-delivery-write ACL
resource "aws_s3_bucket" "log_bucket" {
  bucket = "log-bucket-unique-name"
  tags = {
    Name        = "Log Bucket"
    Environment = "Production"
  }
}

resource "aws_s3_bucket_acl" "log_bucket_acl" {
  bucket = aws_s3_bucket.log_bucket.id
  acl    = "log-delivery-write"
}

# S3 Bucket Logging Configuration
resource "aws_s3_bucket_logging" "main_bucket_logging" {
  bucket        = aws_s3_bucket.main_bucket.id
  target_bucket = aws_s3_bucket.log_bucket.id
  target_prefix = "logs/"
}