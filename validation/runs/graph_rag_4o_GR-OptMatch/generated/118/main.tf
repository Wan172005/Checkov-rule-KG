provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

resource "aws_s3_bucket" "mybucket" {
  bucket = "mybucket" # Name of the bucket
  tags = {
    Name        = "My bucket"
    Environment = "Production"
  }
}

resource "aws_s3_bucket_versioning" "mybucket_versioning" {
  bucket = aws_s3_bucket.mybucket.id

  versioning_configuration {
    status = "Enabled" # Enable versioning
  }
}

resource "aws_s3_bucket_object_lock_configuration" "mybucket_object_lock" {
  bucket = aws_s3_bucket.mybucket.id

  rule {
    default_retention {
      mode = "COMPLIANCE" # Compliance mode for object lock
      days = 5            # Retention period of 5 days
    }
  }
}