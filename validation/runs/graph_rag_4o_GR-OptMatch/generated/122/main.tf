# Configure the AWS provider
provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

# Create an S3 bucket
resource "aws_s3_bucket" "example" {
  bucket = "your_bucket_name"

  tags = {
    Name        = "Your Bucket"
    Environment = "Production"
  }
}

# Upload an object to the S3 bucket
resource "aws_s3_object" "object" {
  bucket = aws_s3_bucket.example.bucket
  key    = "new_object_key"
  source = "path/to/file"

  # Optional: Add metadata or encryption if needed
  tags = {
    Name = "Example Object"
  }
}