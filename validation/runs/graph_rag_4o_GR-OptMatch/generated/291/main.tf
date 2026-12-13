# Configure the AWS provider
provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

# Create an S3 bucket
resource "aws_s3_bucket" "example" {
  bucket = "example-bucket-with-versioning-disabled" # Replace with a unique bucket name

  tags = {
    Name        = "Example Bucket"
    Environment = "Dev"
  }
}

# Disable versioning for the S3 bucket
resource "aws_s3_bucket_versioning" "example" {
  bucket = aws_s3_bucket.example.id

  versioning_configuration {
    status = "Disabled"
  }
}