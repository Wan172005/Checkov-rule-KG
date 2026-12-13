# Provider Configuration
provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

# Create an S3 Bucket
resource "aws_s3_bucket" "static_website_bucket" {
  bucket = "my-static-website-bucket" # Replace with a unique bucket name

  tags = {
    Name        = "Static Website Bucket"
    Environment = "Production"
  }
}

# Configure the S3 Bucket for Website Hosting
resource "aws_s3_bucket_website_configuration" "static_website_config" {
  bucket = aws_s3_bucket.static_website_bucket.id

  index_document {
    suffix = "index.html"
  }
}