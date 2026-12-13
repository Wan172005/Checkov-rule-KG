provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "bucket_a" {
  bucket = "a"
}

resource "aws_s3_bucket" "logging_bucket" {
  bucket = "logging-680235478471"
}

resource "aws_s3_bucket_logging" "bucket_a_logging" {
  bucket        = aws_s3_bucket.bucket_a.id
  target_bucket = aws_s3_bucket.logging_bucket.id
  target_prefix = "log/"
}