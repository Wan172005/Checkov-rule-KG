provider "aws" {
  region = "us-east-1"
}

# Create the main S3 bucket
resource "aws_s3_bucket" "mybucket" {
  bucket = "mybucket"
}

# Enable versioning for the main bucket (required for inventory configuration)
resource "aws_s3_bucket_versioning" "mybucket_versioning" {
  bucket = aws_s3_bucket.mybucket.id

  versioning_configuration {
    status = "Enabled"
  }
}

# Create the destination bucket for inventory results
resource "aws_s3_bucket" "inventory_bucket" {
  bucket = "mybucket-inventory"
}

# Add inventory configuration to the main bucket
resource "aws_s3_bucket_inventory" "mybucket_inventory" {
  bucket = aws_s3_bucket.mybucket.id
  name   = "DailyInventoryReport"

  included_object_versions = "All"

  schedule {
    frequency = "Daily"
  }

  destination {
    bucket {
      format     = "CSV"
      bucket_arn = aws_s3_bucket.inventory_bucket.arn
    }
  }
}