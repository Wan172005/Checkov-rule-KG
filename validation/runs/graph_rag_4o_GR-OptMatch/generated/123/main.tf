# Configure the AWS provider
provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

# Create an S3 bucket with a specified name
resource "aws_s3_bucket" "example" {
  bucket = "example-bucket-name" # Replace with your desired bucket name

  tags = {
    Name        = "Example S3 Bucket"
    Environment = "Production"
  }
}

# Configure ownership controls for the S3 bucket
resource "aws_s3_bucket_ownership_controls" "example" {
  bucket = aws_s3_bucket.example.id

  rule {
    object_ownership = "BucketOwnerPreferred"
  }
}