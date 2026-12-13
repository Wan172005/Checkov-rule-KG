provider "aws" {
  region = "us-east-1"
}

# Create an S3 bucket
resource "aws_s3_bucket" "example" {
  bucket = "example-bucket-owner-pays"

  tags = {
    Name        = "ExampleBucket"
    Environment = "Dev"
  }
}

# Configure the payment settings for the S3 bucket
resource "aws_s3_bucket_request_payment_configuration" "example" {
  bucket = aws_s3_bucket.example.id
  payer  = "BucketOwner"
}