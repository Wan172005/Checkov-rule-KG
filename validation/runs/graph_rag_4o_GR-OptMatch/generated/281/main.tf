provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

# Create a KMS key for encryption
resource "aws_kms_key" "example" {
  description             = "KMS key for S3 bucket encryption"
  enable_key_rotation     = true
  deletion_window_in_days = 10

  tags = {
    Name = "S3BucketKMSKey"
  }
}

# Create an S3 bucket
resource "aws_s3_bucket" "example" {
  bucket = "my-secure-s3-bucket-${random_string.suffix.result}" # Ensure uniqueness with a random suffix

  tags = {
    Name        = "MySecureS3Bucket"
    Environment = "Production"
  }
}

# Add server-side encryption configuration to the S3 bucket
resource "aws_s3_bucket_server_side_encryption_configuration" "example" {
  bucket = aws_s3_bucket.example.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = aws_kms_key.example.arn
    }
  }
}

# Generate a random string to ensure bucket name uniqueness
resource "random_string" "suffix" {
  length  = 6
  special = false
  upper   = false
}