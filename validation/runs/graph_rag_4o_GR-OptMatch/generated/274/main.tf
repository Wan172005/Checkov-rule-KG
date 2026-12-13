provider "aws" {
  region = "us-east-1"
}

# Create the source bucket
resource "aws_s3_bucket" "source_bucket" {
  bucket = "source-bucket-for-inventory"
  acl    = "private"

  tags = {
    Name        = "SourceBucket"
    Environment = "Production"
  }
}

# Create the destination bucket
resource "aws_s3_bucket" "destination_bucket" {
  bucket = "destination-bucket-for-inventory"
  acl    = "private"

  tags = {
    Name        = "DestinationBucket"
    Environment = "Production"
  }
}

# IAM Role for S3 Inventory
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

# IAM Policy for S3 Inventory Role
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
        Resource = "${aws_s3_bucket.destination_bucket.arn}/*"
      },
      {
        Effect = "Allow"
        Action = [
          "s3:GetBucketLocation",
          "s3:ListBucket"
        ]
        Resource = aws_s3_bucket.destination_bucket.arn
      }
    ]
  })
}

# Attach the policy to the role
resource "aws_iam_role_policy_attachment" "s3_inventory_role_attachment" {
  role       = aws_iam_role.s3_inventory_role.name
  policy_arn = aws_iam_policy.s3_inventory_policy.arn
}

# Configure the inventory report
resource "aws_s3_bucket_inventory" "inventory" {
  bucket = aws_s3_bucket.source_bucket.id
  name   = "weekly-inventory-report"

  included_object_versions = "Current"

  schedule {
    frequency = "Weekly"
  }

  destination {
    bucket {
      format     = "CSV"
      bucket_arn = aws_s3_bucket.destination_bucket.arn
      prefix     = "inventory-reports/"
    }
  }

  # Use the IAM role for inventory
  destination {
    bucket {
      account_id = data.aws_caller_identity.current.account_id
      role_arn   = aws_iam_role.s3_inventory_role.arn
    }
  }
}

# Data source to get the current AWS account ID
data "aws_caller_identity" "current" {}