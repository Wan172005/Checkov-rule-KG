# Configure the AWS provider
provider "aws" {
  region = "us-east-1"
}

# Create an S3 bucket
resource "aws_s3_bucket" "example" {
  bucket = "example-s3-bucket-with-versioning-disabled"

  tags = {
    Name        = "Example S3 Bucket"
    Environment = "Test"
  }
}

# Disable versioning for the S3 bucket
resource "aws_s3_bucket_versioning" "example" {
  bucket = aws_s3_bucket.example.id

  versioning_configuration {
    status = "Disabled"
  }
}