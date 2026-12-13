provider "aws" {
  region = "us-east-1"
}

# Create an S3 bucket for data storage
resource "aws_s3_bucket" "archive_bucket" {
  bucket = "my-archive-bucket"
}

resource "aws_s3_bucket_acl" "archive_bucket_acl" {
  bucket = aws_s3_bucket.archive_bucket.id
  acl    = "private"
}

# Configure lifecycle rules for transitioning objects to Glacier storage
resource "aws_s3_bucket_lifecycle_configuration" "archive_bucket_lifecycle" {
  bucket = aws_s3_bucket.archive_bucket.id

  rule {
    id = "archive-transition"

    filter {
      prefix = "archive/"
    }

    status = "Enabled"

    transition {
      days          = 30
      storage_class = "GLACIER"
    }
  }
}

# Create a Glacier vault for long-term archiving
resource "aws_glacier_vault" "archive_vault" {
  name = "my-archive-vault"

  tags = {
    Environment = "Production"
    Purpose     = "LongTermArchiving"
  }
}

# Apply a vault lock policy to enforce compliance
data "aws_iam_policy_document" "vault_lock_policy" {
  statement {
    sid    = "AllowArchiveRetrieval"
    effect = "Allow"

    actions = [
      "glacier:InitiateJob",
      "glacier:GetJobOutput",
      "glacier:DeleteArchive"
    ]

    resources = ["arn:aws:glacier:${var.aws_region}:${data.aws_caller_identity.current.account_id}:vaults/${aws_glacier_vault.archive_vault.name}"]
  }
}

resource "aws_glacier_vault_lock" "archive_vault_lock" {
  vault_name    = aws_glacier_vault.archive_vault.name
  complete_lock = true
  policy        = data.aws_iam_policy_document.vault_lock_policy.json
}

# Variables for dynamic configuration
variable "aws_region" {
  default = "us-east-1"
}

data "aws_caller_identity" "current" {}