provider "aws" {
  region = "us-east-1"
}

# Create the S3 bucket
resource "aws_s3_bucket" "mybucket" {
  bucket = "mybucket"

  tags = {
    Name        = "My bucket"
    Environment = "Production"
  }
}

# Configure inventory for the bucket
resource "aws_s3_bucket_inventory" "mybucket_inventory" {
  bucket = aws_s3_bucket.mybucket.id
  name   = "DailyInventory"

  included_object_versions = "All"

  schedule {
    frequency = "Daily"
  }

  destination {
    bucket {
      format     = "CSV"
      bucket_arn = aws_s3_bucket.mybucket.arn
    }
  }

  enabled = true
}