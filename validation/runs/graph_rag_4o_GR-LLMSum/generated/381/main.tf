provider "aws" {
  region = "us-east-1"
}

# Create an S3 bucket
resource "aws_s3_bucket" "example_bucket" {
  bucket = "example-bucket-dlm-glacier"
  acl    = "private"
}

# Enable versioning for the S3 bucket
resource "aws_s3_bucket_versioning" "example_versioning" {
  bucket = aws_s3_bucket.example_bucket.id

  versioning_configuration {
    status = "Enabled"
  }
}

# Create lifecycle configuration for the S3 bucket
resource "aws_s3_bucket_lifecycle_configuration" "example_lifecycle" {
  bucket = aws_s3_bucket.example_bucket.id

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

# Create a Glacier vault
resource "aws_glacier_vault" "example_vault" {
  name = "example-glacier-vault"

  notification {
    sns_topic = aws_sns_topic.glacier_notifications.arn
    events    = ["ArchiveRetrievalCompleted", "InventoryRetrievalCompleted"]
  }

  tags = {
    Environment = "Production"
    Purpose     = "Data Archival"
  }
}

# Create an SNS topic for Glacier notifications
resource "aws_sns_topic" "glacier_notifications" {
  name = "glacier-notifications-topic"
}

# Create an IAM policy for Glacier access
data "aws_iam_policy_document" "glacier_access_policy" {
  statement {
    sid    = "AllowGlacierAccess"
    effect = "Allow"

    principals {
      type        = "*"
      identifiers = ["*"]
    }

    actions = [
      "glacier:InitiateJob",
      "glacier:GetJobOutput",
    ]

    resources = [aws_glacier_vault.example_vault.arn]
  }
}

# Attach the access policy to the Glacier vault
resource "aws_glacier_vault_lock" "example_vault_lock" {
  vault_name = aws_glacier_vault.example_vault.name
  policy     = data.aws_iam_policy_document.glacier_access_policy.json
}

# Output the S3 bucket name and Glacier vault name
output "s3_bucket_name" {
  value = aws_s3_bucket.example_bucket.bucket
}

output "glacier_vault_name" {
  value = aws_glacier_vault.example_vault.name
}