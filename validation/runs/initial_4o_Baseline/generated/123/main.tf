provider "aws" {
  region = "us-west-2"
}

resource "aws_s3_bucket" "example_bucket" {
  bucket = "my-unique-bucket-name-12345"

  tags = {
    Name        = "Example S3 Bucket"
    Environment = "Dev"
  }
}

resource "aws_s3_bucket_ownership_controls" "example_bucket_ownership_controls" {
  bucket = aws_s3_bucket.example_bucket.id

  rule {
    object_ownership = "BucketOwnerPreferred"
  }
}