terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

resource "aws_s3_bucket" "example" {
  bucket = "my-website-bucket" # Replace with your desired bucket name

  tags = {
    Name        = "My Website Bucket"
    Environment = "Production"
  }
}

resource "aws_s3_bucket_cors_configuration" "example" {
  bucket = aws_s3_bucket.example.id

  cors_rule {
    allowed_methods = ["POST", "GET"]
    allowed_origins = ["https://domain.com"]
    allowed_headers = ["*"] # Allow all headers
    expose_headers  = ["ETag"] # Expose ETag header
    max_age_seconds = 3600 # Cache the CORS response for 1 hour
  }
}