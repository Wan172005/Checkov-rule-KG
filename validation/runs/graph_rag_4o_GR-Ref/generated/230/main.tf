provider "aws" {
  region = "us-east-1"
}

# Create an S3 bucket
resource "aws_s3_bucket" "example" {
  bucket = "my-ttl-enabled-bucket"

  tags = {
    Name        = "My TTL Bucket"
    Environment = "Production"
  }
}

# Configure lifecycle rules for the S3 bucket
resource "aws_s3_bucket_lifecycle_configuration" "example" {
  bucket = aws_s3_bucket.example.id

  rule {
    id     = "expire-objects-after-30-days"
    status = "Enabled"

    # Expiration rule: Delete objects after 30 days
    expiration {
      days = 30
    }

    # Optional: Apply the rule only to objects with a specific prefix
    filter {
      prefix = "logs/"
    }
  }
}