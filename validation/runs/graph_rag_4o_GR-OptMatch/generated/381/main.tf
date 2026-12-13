provider "aws" {
  region = "us-east-1"
}

# Create an S3 bucket
resource "aws_s3_bucket" "archive_bucket" {
  bucket = "my-archive-bucket"
}

# Set the bucket ACL to private
resource "aws_s3_bucket_acl" "archive_bucket_acl" {
  bucket = aws_s3_bucket.archive_bucket.id
  acl    = "private"
}

# Enable versioning for the S3 bucket
resource "aws_s3_bucket_versioning" "archive_bucket_versioning" {
  bucket = aws_s3_bucket.archive_bucket.id

  versioning_configuration {
    status = "Enabled"
  }
}

# Configure lifecycle rules for the S3 bucket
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
      days = 365
    }
  }
}

# Create a Glacier vault
resource "aws_glacier_vault" "archive_vault" {
  name = "my-glacier-vault"

  tags = {
    Environment = "Production"
    Purpose     = "Archival"
  }
}

# Optional: Configure notifications for the Glacier vault
resource "aws_sns_topic" "glacier_notifications" {
  name = "glacier-notifications-topic"
}

resource "aws_glacier_vault" "archive_vault_with_notifications" {
  name = "my-glacier-vault-with-notifications"

  notification {
    sns_topic = aws_sns_topic.glacier_notifications.arn
    events    = ["ArchiveRetrievalCompleted", "InventoryRetrievalCompleted"]
  }

  tags = {
    Environment = "Production"
    Purpose     = "Archival"
  }
}

# Optional: Define an access policy for the Glacier vault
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

    resources = ["arn:aws:glacier:us-east-1:123456789012:vaults/my-glacier-vault"]
  }
}

resource "aws_glacier_vault" "archive_vault_with_policy" {
  name          = "my-glacier-vault-with-policy"
  access_policy = data.aws_iam_policy_document.glacier_access_policy.json

  tags = {
    Environment = "Production"
    Purpose     = "Archival"
  }
}