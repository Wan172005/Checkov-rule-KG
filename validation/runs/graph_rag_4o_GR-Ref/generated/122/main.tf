terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

# Create an S3 bucket
resource "aws_s3_bucket" "example" {
  bucket = "your_bucket_name"

  tags = {
    Name        = "Your Bucket"
    Environment = "Dev"
  }
}

# Upload an object to the S3 bucket
resource "aws_s3_object" "object" {
  bucket = aws_s3_bucket.example.id
  key    = "new_object_key"
  source = "path/to/file"

  # Optional: Add metadata or other configurations if needed
  tags = {
    Name = "My Object"
  }
}