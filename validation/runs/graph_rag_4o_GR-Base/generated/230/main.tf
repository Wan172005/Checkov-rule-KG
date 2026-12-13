provider "aws" {
  region = "us-east-1"
}

# Create an S3 bucket
resource "aws_s3_bucket" "example" {
  bucket = "my-ttl-enabled-bucket"

  tags = {
    Name        = "TTL Bucket"
    Environment = "Production"
  }
}

# Configure lifecycle rules for data expiration
resource "aws_s3_bucket_lifecycle_configuration" "example" {
  bucket = aws_s3_bucket.example.id

  rule {
    id     = "expire-data-after-30-days"
    status = "Enabled"

    expiration {
      days = 30
    }
  }
}