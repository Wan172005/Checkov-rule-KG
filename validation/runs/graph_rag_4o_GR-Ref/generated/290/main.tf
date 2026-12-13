# Provider Configuration
provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

# Create an S3 Bucket
resource "aws_s3_bucket" "example" {
  bucket = "my-example-bucket" # Replace with a unique bucket name

  tags = {
    Name        = "Example Bucket"
    Environment = "Development"
  }
}

# Enable Versioning for the S3 Bucket
resource "aws_s3_bucket_versioning" "example" {
  bucket = aws_s3_bucket.example.id

  versioning_configuration {
    status = "Enabled" # Enable versioning
  }
}