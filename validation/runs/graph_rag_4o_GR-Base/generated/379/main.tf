provider "aws" {
  region = "us-east-1"
}

# Create an S3 bucket for storing data
resource "aws_s3_bucket" "archive_bucket" {
  bucket = "long-term-archive-bucket"
  acl    = "private"

  tags = {
    Name        = "LongTermArchiveBucket"
    Environment = "Production"
  }
}

# Configure lifecycle rules for the S3 bucket to transition objects to Glacier
resource "aws_s3_bucket_lifecycle_configuration" "archive_lifecycle" {
  bucket = aws_s3_bucket.archive_bucket.id

  rule {
    id     = "transition-to-glacier"
    status = "Enabled"

    transition {
      days          = 30
      storage_class = "GLACIER"
    }

    expiration {
      days = 3650 # Expire objects after 10 years
    }
  }
}

# Create a Glacier Vault for long-term archiving
resource "aws_glacier_vault" "archive_vault" {
  name = "long-term-archive-vault"

  tags = {
    Name        = "LongTermArchiveVault"
    Environment = "Production"
  }
}

# Define an IAM policy for the Glacier Vault
data "aws_iam_policy_document" "glacier_vault_policy" {
  statement {
    actions   = ["glacier:DeleteArchive"]
    effect    = "Deny"
    resources = [aws_glacier_vault.archive_vault.arn]

    condition {
      test     = "NumericLessThanEquals"
      variable = "glacier:ArchiveAgeinDays"
      values   = ["365"]
    }
  }
}

# Apply a Vault Lock policy to enforce compliance
resource "aws_glacier_vault_lock" "vault_lock" {
  complete_lock = true
  policy        = data.aws_iam_policy_document.glacier_vault_policy.json
  vault_name    = aws_glacier_vault.archive_vault.name
}