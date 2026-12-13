provider "aws" {
  region = "us-east-1"
}

# Create the primary S3 bucket
resource "aws_s3_bucket" "primary_bucket" {
  bucket = "my-primary-bucket"
  acl    = "private"

  tags = {
    Name        = "PrimaryBucket"
    Environment = "Production"
  }
}

# Create the logging S3 bucket
resource "aws_s3_bucket" "logging_bucket" {
  bucket = "my-logging-bucket"
  acl    = "log-delivery-write"

  tags = {
    Name        = "LoggingBucket"
    Environment = "Production"
  }
}

# Configure server access logging for the primary bucket
resource "aws_s3_bucket_logging" "primary_bucket_logging" {
  bucket        = aws_s3_bucket.primary_bucket.id
  target_bucket = aws_s3_bucket.logging_bucket.id
  target_prefix = "logs/"

  # Optional: Add tags for logging configuration
  tags = {
    LoggingEnabled = "true"
  }
}