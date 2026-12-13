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

resource "aws_s3_bucket" "example" {
  bucket = "your_bucket_name"

  tags = {
    Name        = "Your Bucket"
    Environment = "Production"
  }
}

resource "aws_s3_object" "object" {
  bucket = aws_s3_bucket.example.bucket
  key    = "new_object_key"
  source = "path/to/file"

  # The filemd5() function ensures the file's integrity during upload
  etag = filemd5("path/to/file")
}