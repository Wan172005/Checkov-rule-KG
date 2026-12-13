provider "aws" {
  region = "us-east-1"
}

# Create a KMS Key for encryption
resource "aws_kms_key" "example" {
  description             = "KMS key for S3 bucket encryption"
  enable_key_rotation     = true
  deletion_window_in_days = 10

  tags = {
    Name        = "S3EncryptionKey"
    Environment = "Production"
  }
}

# Create an S3 bucket
resource "aws_s3_bucket" "example" {
  bucket = "my-encrypted-s3-bucket"

  tags = {
    Name        = "MyEncryptedBucket"
    Environment = "Production"
  }
}

# Apply server-side encryption configuration to the S3 bucket
resource "aws_s3_bucket_server_side_encryption_configuration" "example" {
  bucket = aws_s3_bucket.example.id

  rule {
    apply_server_side_encryption_by_default {
      kms_master_key_id = aws_kms_key.example.arn
      sse_algorithm     = "aws:kms"
    }
  }
}