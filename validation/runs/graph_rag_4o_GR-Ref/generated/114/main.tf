# Configure the AWS provider
provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

# Create the S3 bucket
resource "aws_s3_bucket" "pike_bucket" {
  bucket = "pike-680235478471"

  tags = {
    Name        = "Pike Bucket"
    Environment = "Production"
  }
}

# Configure public access block settings for the S3 bucket
resource "aws_s3_bucket_public_access_block" "pike_bucket_public_access" {
  bucket = aws_s3_bucket.pike_bucket.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = false
  restrict_public_buckets = true
}