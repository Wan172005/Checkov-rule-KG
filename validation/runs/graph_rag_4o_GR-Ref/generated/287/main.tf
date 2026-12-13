# Configure the AWS provider
provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

# Create an S3 bucket
resource "aws_s3_bucket" "example" {
  bucket = "example-s3-bucket-terraform" # Replace with a unique bucket name

  tags = {
    Name        = "Example S3 Bucket"
    Environment = "Dev"
  }
}

# Configure the payment settings for the S3 bucket
resource "aws_s3_bucket_request_payment_configuration" "example" {
  bucket = aws_s3_bucket.example.id
  payer  = "Requester" # Specifies that the requester pays for download and request fees
}