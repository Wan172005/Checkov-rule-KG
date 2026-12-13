provider "aws" {
  region = "us-east-1"
}

# Create the main S3 bucket for storing objects
resource "aws_s3_bucket" "main_bucket" {
  bucket = "main-bucket-for-objects"

  tags = {
    Name        = "Main Bucket"
    Environment = "Production"
  }
}

# Create the inventory S3 bucket for storing inventory reports
resource "aws_s3_bucket" "inventory_bucket" {
  bucket = "inventory-bucket-for-reports"

  tags = {
    Name        = "Inventory Bucket"
    Environment = "Production"
  }
}

# Configure inventory reporting for the main bucket
resource "aws_s3_bucket_inventory" "main_bucket_inventory" {
  bucket = aws_s3_bucket.main_bucket.id
  name   = "WeeklyInventoryReport"

  included_object_versions = "Current"

  schedule {
    frequency = "Weekly"
  }

  destination {
    bucket {
      format     = "CSV"
      bucket_arn = aws_s3_bucket.inventory_bucket.arn
    }
  }
}