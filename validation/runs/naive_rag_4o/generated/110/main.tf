provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "source_bucket" {
  bucket = "a"
}

resource "aws_s3_bucket_acl" "source_bucket_acl" {
  bucket = aws_s3_bucket.source_bucket.id
  acl    = "private"
}

resource "aws_s3_bucket" "target_bucket" {
  bucket = "logging-680235478471"
}

resource "aws_s3_bucket_acl" "target_bucket_acl" {
  bucket = aws_s3_bucket.target_bucket.id
  acl    = "log-delivery-write"
}

resource "aws_s3_bucket_logging" "source_bucket_logging" {
  bucket        = aws_s3_bucket.source_bucket.id
  target_bucket = aws_s3_bucket.target_bucket.id
  target_prefix = "log/"
}