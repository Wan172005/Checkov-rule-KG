# Provider Configuration
provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

# KMS Key Resource
resource "aws_kms_key" "example" {
  description             = "KMS key for S3 bucket encryption"
  deletion_window_in_days = 10
  enable_key_rotation     = true

  tags = {
    Name = "S3BucketEncryptionKey"
  }
}

# S3 Bucket Resource
resource "aws_s3_bucket" "example" {
  bucket = "example-s3-bucket-name" # Replace with your desired bucket name

  tags = {
    Name        = "ExampleS3Bucket"
    Environment = "Production"
  }
}

# S3 Bucket Server-Side Encryption Configuration
resource "aws_s3_bucket_server_side_encryption_configuration" "example" {
  bucket = aws_s3_bucket.example.id

  rule {
    apply_server_side_encryption_by_default {
      kms_master_key_id = aws_kms_key.example.arn
      sse_algorithm     = "aws:kms"
    }
  }
}