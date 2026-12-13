provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "example" {
  bucket = "example-bucket"

  tags = {
    Name        = "example-bucket"
    Environment = "Production"
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "example" {
  bucket = aws_s3_bucket.example.id

  rule {
    id     = "example-lifecycle-rule"
    status = "Enabled"

    # Example: Add transition or expiration actions here if needed
  }
}