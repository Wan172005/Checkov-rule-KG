# Configure the AWS provider
provider "aws" {
  region = "us-east-1"
}

# Create an S3 bucket
resource "aws_s3_bucket" "example" {
  bucket = "my-custom-ttl-bucket"

  tags = {
    Name        = "MyCustomTTLBucket"
    Environment = "Dev"
  }
}

# Configure the S3 bucket lifecycle configuration with a custom TTL
resource "aws_s3_bucket_lifecycle_configuration" "example" {
  bucket = aws_s3_bucket.example.id

  rule {
    id     = "custom-ttl-rule"
    status = "Enabled"

    # Expiration action to delete objects after 30 days
    expiration {
      days = 30
    }
  }
}