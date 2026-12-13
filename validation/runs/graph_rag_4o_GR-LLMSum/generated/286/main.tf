# Provider Configuration
provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

# Create an S3 Bucket
resource "aws_s3_bucket" "example" {
  bucket = "example-unique-bucket-name" # Replace with a globally unique bucket name
}

# Configure Public Access Block for the S3 Bucket
resource "aws_s3_bucket_public_access_block" "example" {
  bucket = aws_s3_bucket.example.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}