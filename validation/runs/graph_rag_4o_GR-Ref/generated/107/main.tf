provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "sample" {
  bucket = "sample"

  tags = {
    Name        = "Sample Bucket"
    Environment = "Production"
  }
}

resource "aws_s3_bucket_versioning" "sample_versioning" {
  bucket                = aws_s3_bucket.sample.id
  expected_bucket_owner = "123456789012"

  versioning_configuration {
    status = "Enabled"
  }
}