provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

# Create an S3 bucket
resource "aws_s3_bucket" "example" {
  bucket = "example-bucket-owner-pays" # Replace with a unique bucket name

  tags = {
    Name        = "Example Bucket"
    Environment = "Dev"
  }
}

# Configure the S3 bucket payment settings
resource "aws_s3_bucket_request_payment_configuration" "example" {
  bucket = aws_s3_bucket.example.id
  payer  = "BucketOwner" # Bucket owner pays for the fees
}