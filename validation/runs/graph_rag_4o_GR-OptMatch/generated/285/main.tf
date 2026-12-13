# Configure the AWS provider
provider "aws" {
  region = "us-east-1"
}

# Create an S3 bucket
resource "aws_s3_bucket" "static_website" {
  bucket = "my-static-website-bucket" # Replace with a unique bucket name
  acl    = "public-read"             # Allow public read access for website hosting

  tags = {
    Name        = "Static Website Bucket"
    Environment = "Production"
  }
}

# Configure the S3 bucket for static website hosting
resource "aws_s3_bucket_website_configuration" "static_website" {
  bucket = aws_s3_bucket.static_website.id

  index_document {
    suffix = "index.html"
  }
}