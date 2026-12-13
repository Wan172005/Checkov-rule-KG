provider "aws" {
  region = "us-east-1"
}

resource "aws_kms_key" "example" {
  description = "KMS key for S3 bucket encryption"
}

resource "aws_s3_bucket" "example" {
  bucket = "my-unique-s3-bucket-name-12345"
  acl    = "private"

  server_side_encryption_configuration {
    rule {
      apply_server_side_encryption_by_default {
        sse_algorithm = "aws:kms"
        kms_master_key_id = aws_kms_key.example.id
      }
    }
  }
}

output "bucket_id" {
  value = aws_s3_bucket.example.id
}

output "kms_key_id" {
  value = aws_kms_key.example.id
}