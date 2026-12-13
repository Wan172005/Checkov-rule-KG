provider "aws" {
  region = "us-east-1"
}

# Create an SNS topic for Glacier notifications
resource "aws_sns_topic" "glacier_notifications" {
  name = "glacier-notifications-topic"
}

# Define an IAM policy for the Glacier vault
data "aws_iam_policy_document" "glacier_access_policy" {
  statement {
    sid    = "AllowReadOnlyAccess"
    effect = "Allow"

    principals {
      type        = "*"
      identifiers = ["*"]
    }

    actions = [
      "glacier:InitiateJob",
      "glacier:GetJobOutput",
      "glacier:ListJobs",
    ]

    resources = ["arn:aws:glacier:us-east-1:123456789012:vaults/MyGlacierVault"]
  }
}

# Create the Glacier vault
resource "aws_glacier_vault" "my_glacier_vault" {
  name = "MyGlacierVault"

  notification {
    sns_topic = aws_sns_topic.glacier_notifications.arn
    events    = ["ArchiveRetrievalCompleted", "InventoryRetrievalCompleted"]
  }

  access_policy = data.aws_iam_policy_document.glacier_access_policy.json

  tags = {
    Environment = "Production"
    Purpose     = "LongTermArchiving"
  }
}

# Define a Vault Lock policy for immutability
data "aws_iam_policy_document" "vault_lock_policy" {
  statement {
    sid    = "EnforceRetentionPolicy"
    effect = "Deny"

    principals {
      type        = "*"
      identifiers = ["*"]
    }

    actions = [
      "glacier:DeleteArchive",
      "glacier:DeleteVault",
    ]

    resources = ["arn:aws:glacier:us-east-1:123456789012:vaults/MyGlacierVault"]
  }
}

resource "aws_glacier_vault_lock" "vault_lock" {
  complete_lock = true
  policy        = data.aws_iam_policy_document.vault_lock_policy.json
  vault_name    = aws_glacier_vault.my_glacier_vault.name
}

# Create an S3 bucket for storing objects before transitioning to Glacier
resource "aws_s3_bucket" "archive_bucket" {
  bucket = "my-archive-bucket"

  tags = {
    Environment = "Production"
    Purpose     = "TemporaryStorage"
  }
}

# Configure lifecycle rules to transition objects to Glacier
resource "aws_s3_bucket_lifecycle_configuration" "archive_bucket_lifecycle" {
  bucket = aws_s3_bucket.archive_bucket.id

  rule {
    id     = "TransitionToGlacier"
    status = "Enabled"

    filter {
      prefix = "archive/"
    }

    transition {
      days          = 30
      storage_class = "GLACIER"
    }

    expiration {
      days = 3650
    }
  }
}