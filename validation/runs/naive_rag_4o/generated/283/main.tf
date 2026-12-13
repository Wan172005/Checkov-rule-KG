provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

resource "aws_s3_bucket" "example" {
  bucket = "my-example-bucket"
  acl    = "private" # Default ACL for the bucket
}

resource "aws_s3_bucket_cors_configuration" "example" {
  bucket = aws_s3_bucket.example.id

  cors_rule {
    allowed_methods = ["POST", "GET"]
    allowed_origins = ["https://domain.com"]
    allowed_headers = ["*"] # Allow all headers
    expose_headers  = ["ETag"] # Expose ETag header
    max_age_seconds = 3600    # Cache preflight response for 1 hour
  }
}

resource "aws_s3_bucket_public_access_block" "example" {
  bucket = aws_s3_bucket.example.id

  block_public_acls   = true
  block_public_policy = true
  ignore_public_acls  = true
  restrict_public_buckets = true
}