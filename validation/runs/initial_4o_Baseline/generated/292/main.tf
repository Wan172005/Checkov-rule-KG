provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "source_bucket" {
  bucket = "my-source-bucket-123456"
}

resource "aws_s3_bucket" "log_bucket" {
  bucket = "my-log-bucket-123456"
}

resource "aws_s3_bucket_logging" "source_logging" {
  bucket        = aws_s3_bucket.source_bucket.id
  target_bucket = aws_s3_bucket.log_bucket.id
  target_prefix = "log/"
}