provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "example_bucket" {
  bucket = "example-bucket"
  
  object_lock_configuration {
    object_lock_enabled = "GOVERNANCE"
    
    rule {
      default_retention {
        mode = "GOVERNANCE"
        days = 90
      }
    }
  }
}

resource "aws_s3_bucket_public_access_block" "example_bucket_block" {
  bucket = aws_s3_bucket.example_bucket.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}