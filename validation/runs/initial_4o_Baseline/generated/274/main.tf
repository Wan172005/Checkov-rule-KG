provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "inventory_bucket" {
  bucket = "my-inventory-bucket"
  acl    = "private"
}

resource "aws_s3_bucket" "main_bucket" {
  bucket = "my-main-bucket"
  acl    = "private"

  versioning {
    enabled = true
  }

  lifecycle {
    prevent_destroy = true
  }
}

resource "aws_s3_bucket_inventory" "csv_inventory" {
  bucket         = aws_s3_bucket.main_bucket.id
  destination {
    bucket         = aws_s3_bucket.inventory_bucket.bucket
    format         = "CSV"
    prefix         = "inventory/"
  }
  enabled        = true
  schedule       = "Weekly"
  included_object_versions = "All"

  filter {
    prefix = "
  }

  optional_fields = [
    "Size",
    "ETag",
    "LastModifiedDate",
    "StorageClass"
  ]
}