# Provider Configuration
provider "aws" {
  region = "us-east-1"
}

# S3 Bucket 1: Main bucket
resource "aws_s3_bucket" "main_bucket" {
  bucket = "main-bucket-terraform-example"
  acl    = "private"

  tags = {
    Name        = "Main Bucket"
    Environment = "Production"
  }
}

# S3 Bucket 2: Log bucket
resource "aws_s3_bucket" "log_bucket" {
  bucket = "log-bucket-terraform-example"
  acl    = "log-delivery-write"

  tags = {
    Name        = "Log Bucket"
    Environment = "Production"
  }
}

# S3 Bucket Logging Configuration
resource "aws_s3_bucket_logging" "main_bucket_logging" {
  bucket        = aws_s3_bucket.main_bucket.id
  target_bucket = aws_s3_bucket.log_bucket.id
  target_prefix = "logs/"
}

# Outputs for verification
output "main_bucket_name" {
  value = aws_s3_bucket.main_bucket.bucket
}

output "log_bucket_name" {
  value = aws_s3_bucket.log_bucket.bucket
}