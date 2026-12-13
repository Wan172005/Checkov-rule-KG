provider "aws" {
  region = "us-west-2"
}

resource "aws_s3_bucket" "my_bucket" {
  bucket = "my-example-bucket-123456"
  acl    = "private"
}

resource "aws_s3_bucket_public_access_block" "my_bucket_access_block" {
  bucket               = aws_s3_bucket.my_bucket.id
  block_public_acls    = true
  ignore_public_acls   = true
  block_public_policy  = true
  restrict_public_buckets = true
}