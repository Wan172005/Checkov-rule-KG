provider "aws" {
  region = "us-east-1"
}

# Create an S3 bucket
resource "aws_s3_bucket" "example_bucket" {
  bucket = "example-glacier-lifecycle-bucket"
  acl    = "private"
}

# Create an S3 bucket lifecycle configuration to transition objects to Glacier
resource "aws_s3_bucket_lifecycle_configuration" "example_lifecycle" {
  bucket = aws_s3_bucket.example_bucket.id

  rule {
    id     = "glacier-transition-rule"
    status = "Enabled"

    filter {
      prefix = "archive/"
    }

    transition {
      days          = 30
      storage_class = "GLACIER"
    }

    noncurrent_version_transition {
      noncurrent_days = 60
      storage_class   = "GLACIER"
    }

    noncurrent_version_expiration {
      noncurrent_days = 90
    }
  }
}

# Create a Glacier vault
resource "aws_glacier_vault" "example_vault" {
  name = "example-glacier-vault"

  tags = {
    Environment = "Production"
    Project     = "DataLifecycleManagement"
  }
}

# Create an IAM role for lifecycle management
resource "aws_iam_role" "lifecycle_role" {
  name = "s3-glacier-lifecycle-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Effect    = "Allow"
        Principal = {
          Service = "s3.amazonaws.com"
        }
      }
    ]
  })
}

# Attach a policy to the IAM role for S3 and Glacier access
resource "aws_iam_policy" "lifecycle_policy" {
  name        = "s3-glacier-lifecycle-policy"
  description = "Policy for S3 lifecycle management with Glacier"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "s3:GetBucketLifecycleConfiguration",
          "s3:PutBucketLifecycleConfiguration",
          "s3:GetObject",
          "s3:PutObject",
          "glacier:UploadArchive",
          "glacier:DeleteArchive",
          "glacier:GetVaultAccessPolicy",
          "glacier:SetVaultAccessPolicy"
        ]
        Effect   = "Allow"
        Resource = [
          aws_s3_bucket.example_bucket.arn,
          aws_glacier_vault.example_vault.arn
        ]
      }
    ]
  })
}

# Attach the policy to the IAM role
resource "aws_iam_role_policy_attachment" "lifecycle_policy_attachment" {
  role       = aws_iam_role.lifecycle_role.name
  policy_arn = aws_iam_policy.lifecycle_policy.arn
}