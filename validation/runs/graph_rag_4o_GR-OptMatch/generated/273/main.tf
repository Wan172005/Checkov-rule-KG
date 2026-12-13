provider "aws" {
  region = "us-east-1"
}

# S3 bucket for storing objects
resource "aws_s3_bucket" "mybucket" {
  bucket = "mybucket"
}

# S3 bucket for storing inventory results
resource "aws_s3_bucket" "inventory_results" {
  bucket = "mybucket-inventory-results"
}

# IAM role for S3 inventory
resource "aws_iam_role" "s3_inventory_role" {
  name = "s3-inventory-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "s3.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}

# IAM policy for S3 inventory role
resource "aws_iam_policy" "s3_inventory_policy" {
  name        = "s3-inventory-policy"
  description = "Policy to allow S3 inventory to write to the destination bucket"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:PutObject"
        ]
        Resource = "${aws_s3_bucket.inventory_results.arn}/*"
      }
    ]
  })
}

# Attach the policy to the role
resource "aws_iam_role_policy_attachment" "s3_inventory_policy_attachment" {
  role       = aws_iam_role.s3_inventory_role.name
  policy_arn = aws_iam_policy.s3_inventory_policy.arn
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
      bucket_arn = aws_s3_bucket.inventory_results.arn
    }
  }
}