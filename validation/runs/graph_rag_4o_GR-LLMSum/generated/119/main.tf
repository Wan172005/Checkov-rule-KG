provider "aws" {
  region = "us-east-1"
}

resource "aws_kms_key" "example_kms" {
  description             = "This KMS key is used for S3 bucket encryption"
  deletion_window_in_days = 7
}

resource "aws_s3_bucket" "example_bucket" {
  bucket = "example-s3-bucket"
}

resource "aws_s3_bucket_server_side_encryption_configuration" "example_encryption" {
  bucket = aws_s3_bucket.example_bucket.id

  rule {
    apply_server_side_encryption_by_default {
      kms_master_key_id = aws_kms_key.example_kms.arn
      sse_algorithm     = "aws:kms"
    }
  }
}