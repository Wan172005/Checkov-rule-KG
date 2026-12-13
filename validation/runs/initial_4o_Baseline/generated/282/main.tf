provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "example_bucket" {
  bucket = "example-bucket-unique-name-123456"
  acl    = "private"
}

resource "aws_s3_bucket_cors_configuration" "example_cors" {
  bucket = aws_s3_bucket.example_bucket.id

  cors_rule {
    allowed_methods = ["GET", "POST"]
    allowed_origins = ["*"]
    allowed_headers = ["*"]
    max_age_seconds = 3000
  }
}