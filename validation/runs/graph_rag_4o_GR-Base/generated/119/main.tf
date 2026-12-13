provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

# Create a KMS key
resource "aws_kms_key" "s3_encryption_key" {
  description             = "KMS key for S3 bucket server-side encryption"
  deletion_window_in_days = 10
}

# Create an S3 bucket
resource "aws_s3_bucket" "encrypted_bucket" {
  bucket = "my-encrypted-s3-bucket" # Replace with your desired bucket name
}

# Configure server-side encryption for the S3 bucket
resource "aws_s3_bucket_server_side_encryption_configuration" "bucket_encryption" {
  bucket = aws_s3_bucket.encrypted_bucket.id

  rule {
    apply_server_side_encryption_by_default {
      kms_master_key_id = aws_kms_key.s3_encryption_key.arn
      sse_algorithm     = "aws:kms"
    }
  }
}