provider "aws" {
  region = "us-east-1"
}

# Primary S3 bucket where objects will be stored
resource "aws_s3_bucket" "primary" {
  bucket = "primary-bucket-for-objects"

  tags = {
    Name        = "PrimaryBucket"
    Environment = "Production"
  }
}

# Secondary S3 bucket to store inventory reports
resource "aws_s3_bucket" "inventory" {
  bucket = "inventory-bucket-for-reports"

  tags = {
    Name        = "InventoryBucket"
    Environment = "Production"
  }
}

# S3 bucket inventory configuration
resource "aws_s3_bucket_inventory" "inventory_config" {
  bucket = aws_s3_bucket.primary.id
  name   = "WeeklyInventoryReport"

  included_object_versions = "Current"

  schedule {
    frequency = "Weekly"
  }

  destination {
    bucket {
      format     = "CSV"
      bucket_arn = aws_s3_bucket.inventory.arn
      prefix     = "inventory-reports/"
    }
  }
}

# IAM policy to allow the primary bucket to write inventory reports to the secondary bucket
resource "aws_iam_policy" "inventory_policy" {
  name        = "InventoryBucketPolicy"
  description = "Policy to allow inventory reports to be written to the inventory bucket"

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Effect   = "Allow",
        Action   = "s3:PutObject",
        Resource = "${aws_s3_bucket.inventory.arn}/*"
      }
    ]
  })
}

# Attach the policy to the primary bucket
resource "aws_s3_bucket_policy" "primary_bucket_policy" {
  bucket = aws_s3_bucket.primary.id

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Effect    = "Allow",
        Principal = "*",
        Action    = "s3:PutObject",
        Resource  = "${aws_s3_bucket.inventory.arn}/*"
      }
    ]
  })
}