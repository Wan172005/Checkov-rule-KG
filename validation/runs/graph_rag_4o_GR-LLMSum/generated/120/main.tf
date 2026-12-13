# Provider Configuration
provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

# Create an S3 Bucket
resource "aws_s3_bucket" "example" {
  bucket = "my-specific-bucket-name" # Replace with your desired bucket name

  tags = {
    Name        = "My S3 Bucket"
    Environment = "Production"
  }
}

# Define S3 Bucket Ownership Controls
resource "aws_s3_bucket_ownership_controls" "example" {
  bucket = aws_s3_bucket.example.id

  rule {
    object_ownership = "BucketOwnerPreferred" # Predefined setting
  }
}

# Define S3 Bucket ACL
resource "aws_s3_bucket_acl" "example" {
  depends_on = [aws_s3_bucket_ownership_controls.example] # Ensure ownership controls are applied first

  bucket = aws_s3_bucket.example.id
  acl    = "private" # Set bucket access to private
}