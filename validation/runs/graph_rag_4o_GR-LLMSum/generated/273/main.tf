# Provider configuration
provider "aws" {
  region = "us-east-1"
}

# Main S3 bucket
resource "aws_s3_bucket" "mybucket" {
  bucket = "mybucket"
}

# Destination S3 bucket for inventory results
resource "aws_s3_bucket" "inventory_bucket" {
  bucket = "mybucket-inventory-results"
}

# S3 bucket inventory configuration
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
      bucket_arn = aws_s3_bucket.inventory_bucket.arn
    }
  }
}