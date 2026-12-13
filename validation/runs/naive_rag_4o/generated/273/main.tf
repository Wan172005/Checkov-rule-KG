provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "source_bucket" {
  bucket = "mybucket"
}

resource "aws_s3_bucket" "destination_bucket" {
  bucket = "mybucket-inventory"
}

resource "aws_s3_bucket_inventory" "inventory_config" {
  bucket = aws_s3_bucket.source_bucket.id
  name   = "DailyInventory"

  included_object_versions = "All"

  schedule {
    frequency = "Daily"
  }

  destination {
    bucket {
      format     = "ORC"
      bucket_arn = aws_s3_bucket.destination_bucket.arn
    }
  }
}