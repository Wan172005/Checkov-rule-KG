provider "aws" {
  region = "us-east-1"
}

# Create an S3 bucket for storing data
resource "aws_s3_bucket" "archive_bucket" {
  bucket = "my-archive-bucket"
  acl    = "private"
}

# Enable versioning for the S3 bucket
resource "aws_s3_bucket_versioning" "archive_bucket_versioning" {
  bucket = aws_s3_bucket.archive_bucket.id
  versioning_configuration {
    status = "Enabled"
  }
}

# Configure lifecycle rules for the S3 bucket to transition objects to Glacier
resource "aws_s3_bucket_lifecycle_configuration" "archive_bucket_lifecycle" {
  depends_on = [aws_s3_bucket_versioning.archive_bucket_versioning]

  bucket = aws_s3_bucket.archive_bucket.id

  rule {
    id     = "archive-to-glacier"
    status = "Enabled"

    filter {
      prefix = "archive/"
    }

    transition {
      days          = 30
      storage_class = "GLACIER"
    }

    expiration {
      days = 3650 # Expire objects after 10 years
    }
  }
}

# Create a Glacier vault for long-term archiving
resource "aws_glacier_vault" "archive_vault" {
  name = "my-glacier-vault"

  tags = {
    Purpose = "LongTermArchiving"
  }
}

# Apply a vault lock policy to the Glacier vault
data "aws_iam_policy_document" "vault_lock_policy" {
  statement {
    sid    = "AllowArchiveRetrieval"
    effect = "Allow"

    actions = [
      "glacier:InitiateJob",
      "glacier:GetJobOutput",
      "glacier:DeleteArchive",
    ]

    resources = [
      "arn:aws:glacier:${var.aws_region}:${data.aws_caller_identity.current.account_id}:vaults/${aws_glacier_vault.archive_vault.name}"
    ]
  }
}

resource "aws_glacier_vault_lock" "archive_vault_lock" {
  complete_lock = true
  policy        = data.aws_iam_policy_document.vault_lock_policy.json
  vault_name    = aws_glacier_vault.archive_vault.name
}

# Variables
variable "aws_region" {
  default = "us-east-1"
}

data "aws_caller_identity" "current" {}