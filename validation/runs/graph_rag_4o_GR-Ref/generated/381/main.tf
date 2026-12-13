provider "aws" {
  region = "us-east-1"
}

# Create an SNS Topic for Glacier Vault Notifications
resource "aws_sns_topic" "glacier_notifications" {
  name = "glacier-notifications-topic"
}

# Create an S3 Bucket
resource "aws_s3_bucket" "archive_bucket" {
  bucket = "my-archive-bucket"

  tags = {
    Name        = "ArchiveBucket"
    Environment = "Production"
  }
}

# Enable Versioning on the S3 Bucket
resource "aws_s3_bucket_versioning" "archive_bucket_versioning" {
  bucket = aws_s3_bucket.archive_bucket.id

  versioning_configuration {
    status = "Enabled"
  }
}

# Create Lifecycle Configuration for S3 Bucket
resource "aws_s3_bucket_lifecycle_configuration" "archive_bucket_lifecycle" {
  bucket = aws_s3_bucket.archive_bucket.id

  rule {
    id     = "transition-to-glacier"
    status = "Enabled"

    filter {
      prefix = "archive/"
    }

    transition {
      days          = 30
      storage_class = "GLACIER"
    }

    expiration {
      days = 365
    }
  }
}

# Create a Glacier Vault
resource "aws_glacier_vault" "archive_vault" {
  name = "my-archive-vault"

  notification {
    sns_topic = aws_sns_topic.glacier_notifications.arn
    events    = ["ArchiveRetrievalCompleted", "InventoryRetrievalCompleted"]
  }

  tags = {
    Name        = "ArchiveVault"
    Environment = "Production"
  }
}

# Optional: Define an Access Policy for the Glacier Vault
data "aws_iam_policy_document" "glacier_access_policy" {
  statement {
    sid    = "AllowReadAccess"
    effect = "Allow"

    principals {
      type        = "*"
      identifiers = ["*"]
    }

    actions = [
      "glacier:InitiateJob",
      "glacier:GetJobOutput",
    ]

    resources = ["arn:aws:glacier:${var.aws_region}:${data.aws_caller_identity.current.account_id}:vaults/${aws_glacier_vault.archive_vault.name}"]
  }
}

resource "aws_glacier_vault" "archive_vault_with_policy" {
  name          = aws_glacier_vault.archive_vault.name
  access_policy = data.aws_iam_policy_document.glacier_access_policy.json
}

# Optional: Create a KMS Key for Encryption
resource "aws_kms_key" "archive_key" {
  description             = "KMS key for S3 bucket and Glacier vault encryption"
  enable_key_rotation     = true
  deletion_window_in_days = 30

  tags = {
    Name        = "ArchiveKey"
    Environment = "Production"
  }
}

resource "aws_s3_bucket" "archive_bucket_with_encryption" {
  bucket = aws_s3_bucket.archive_bucket.bucket

  server_side_encryption_configuration {
    rule {
      apply_server_side_encryption_by_default {
        sse_algorithm = "aws:kms"
        kms_master_key_id = aws_kms_key.archive_key.arn
      }
    }
  }
}

variable "aws_region" {
  default = "us-east-1"
}