provider "aws" {
  region = "us-east-1"
}

# Create the source S3 bucket
resource "aws_s3_bucket" "source_bucket" {
  bucket = "source-bucket-inventory-example"
  acl    = "private"
}

# Enable versioning on the source bucket
resource "aws_s3_bucket_versioning" "source_bucket_versioning" {
  bucket = aws_s3_bucket.source_bucket.id

  versioning_configuration {
    status = "Enabled"
  }
}

# Create the destination S3 bucket for inventory reports
resource "aws_s3_bucket" "destination_bucket" {
  bucket = "destination-bucket-inventory-example"
  acl    = "private"
}

# Create an IAM role for S3 inventory to write to the destination bucket
resource "aws_iam_role" "inventory_role" {
  name = "s3_inventory_role"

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

# Attach a policy to the IAM role to allow writing inventory reports to the destination bucket
resource "aws_iam_policy" "inventory_policy" {
  name        = "s3_inventory_policy"
  description = "Policy to allow S3 inventory to write to the destination bucket"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = [
          "s3:PutObject"
        ]
        Resource = "${aws_s3_bucket.destination_bucket.arn}/*"
      },
      {
        Effect   = "Allow"
        Action   = [
          "s3:GetBucketAcl",
          "s3:ListBucket"
        ]
        Resource = aws_s3_bucket.destination_bucket.arn
      }
    ]
  })
}

# Attach the policy to the IAM role
resource "aws_iam_role_policy_attachment" "inventory_policy_attachment" {
  role       = aws_iam_role.inventory_role.name
  policy_arn = aws_iam_policy.inventory_policy.arn
}

# Configure the S3 bucket inventory
resource "aws_s3_bucket_inventory" "source_bucket_inventory" {
  bucket = aws_s3_bucket.source_bucket.id
  name   = "weekly-inventory"

  included_object_versions = "Current"

  schedule {
    frequency = "Weekly"
  }

  destination {
    bucket {
      format = "CSV"
      bucket_arn = aws_s3_bucket.destination_bucket.arn
      account_id = data.aws_caller_identity.current.account_id
      role_arn   = aws_iam_role.inventory_role.arn
    }
  }
}

# Data source to get the current AWS account ID
data "aws_caller_identity" "current" {}