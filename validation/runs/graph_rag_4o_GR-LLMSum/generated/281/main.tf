# AWS Provider Configuration
provider "aws" {
  region = "us-east-1"
}

# Create a KMS Key
resource "aws_kms_key" "example" {
  description         = "KMS key for encrypting S3 bucket objects"
  enable_key_rotation = true
  deletion_window_in_days = 10

  tags = {
    Name = "example-kms-key"
  }
}

# Create an S3 Bucket
resource "aws_s3_bucket" "example" {
  bucket = "example-s3-bucket-${random_id.bucket_suffix.hex}" # Ensure unique bucket name

  tags = {
    Name        = "example-s3-bucket"
    Environment = "Production"
  }
}

# Generate a random suffix for the bucket name
resource "random_id" "bucket_suffix" {
  byte_length = 4
}

# Apply Server-Side Encryption to the S3 Bucket
resource "aws_s3_bucket_server_side_encryption_configuration" "example" {
  bucket = aws_s3_bucket.example.id

  rule {
    apply_server_side_encryption_by_default {
      kms_master_key_id = aws_kms_key.example.arn
      sse_algorithm     = "aws:kms"
    }
  }
}