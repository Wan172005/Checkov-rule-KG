provider "aws" {
  region = "us-east-1"
}

# Create an S3 bucket for storing data
resource "aws_s3_bucket" "data_bucket" {
  bucket = "my-data-bucket"
  acl    = "private"

  tags = {
    Name        = "DataBucket"
    Environment = "Production"
  }
}

# Create a Glacier Vault for archiving data
resource "aws_glacier_vault" "archive_vault" {
  name = "my-glacier-vault"

  tags = {
    Name        = "ArchiveVault"
    Environment = "Production"
  }
}

# IAM Role for AWS Data Lifecycle Manager
resource "aws_iam_role" "dlm_role" {
  name = "dlm-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Effect    = "Allow"
        Principal = {
          Service = "dlm.amazonaws.com"
        }
      }
    ]
  })
}

# IAM Policy for DLM to access Glacier Vault and S3 bucket
resource "aws_iam_policy" "dlm_policy" {
  name        = "dlm-policy"
  description = "Policy for DLM to manage lifecycle transitions"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = [
          "s3:GetBucketLifecycleConfiguration",
          "s3:PutBucketLifecycleConfiguration",
          "s3:GetObject",
          "s3:PutObject",
          "glacier:InitiateJob",
          "glacier:GetJobOutput",
          "glacier:UploadArchive",
          "glacier:DeleteArchive"
        ]
        Resource = [
          aws_s3_bucket.data_bucket.arn,
          aws_glacier_vault.archive_vault.arn
        ]
      }
    ]
  })
}

# Attach the policy to the IAM role
resource "aws_iam_role_policy_attachment" "dlm_policy_attachment" {
  role       = aws_iam_role.dlm_role.name
  policy_arn = aws_iam_policy.dlm_policy.arn
}

# S3 Bucket Lifecycle Configuration to transition data to Glacier
resource "aws_s3_bucket_lifecycle_configuration" "lifecycle" {
  bucket = aws_s3_bucket.data_bucket.id

  rule {
    id     = "transition-to-glacier"
    status = "Enabled"

    transition {
      days          = 30
      storage_class = "GLACIER"
    }
  }
}

output "glacier_vault_arn" {
  value = aws_glacier_vault.archive_vault.arn
}

output "s3_bucket_name" {
  value = aws_s3_bucket.data_bucket.bucket
}