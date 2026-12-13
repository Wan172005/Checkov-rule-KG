provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "example" {
  bucket = "my-ttl-enabled-bucket"

  tags = {
    Name        = "TTL Bucket"
    Environment = "Production"
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "example" {
  bucket = aws_s3_bucket.example.id

  rule {
    id     = "custom-ttl-rule"
    status = "Enabled"

    expiration {
      days = 30 # Custom TTL: Objects will expire after 30 days
    }
  }
}