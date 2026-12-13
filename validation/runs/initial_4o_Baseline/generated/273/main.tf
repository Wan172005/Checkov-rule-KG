provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "mybucket" {
  bucket = "mybucket"
}

resource "aws_s3_bucket_inventory" "mybucket_inventory" {
  bucket = aws_s3_bucket.mybucket.id
  name   = "mybucket-inventory"
  included_object_versions = "All"
  format = "CSV"
  destination {
    bucket_arn = aws_s3_bucket.mybucket.arn
    format     = "CSV"
    output_schema = "Bucket-Inventory-V1"
  }

  schedule {
    frequency = "Daily"
  }
}