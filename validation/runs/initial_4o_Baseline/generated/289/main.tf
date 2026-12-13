provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "example" {
  bucket        = "my-example-bucket"
  acl           = "private"
  bucket_owner_full_control = true

  tags = {
    Name        = "My Example Bucket"
    Environment = "Dev"
  }
}

resource "aws_s3_bucket_bucket_owner_enforced" "bucket_owner_enforced" {
  bucket = aws_s3_bucket.example.id
}