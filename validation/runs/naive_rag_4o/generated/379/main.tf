provider "aws" {
  region = "us-east-1"
}

# Create an SNS Topic for Glacier notifications
resource "aws_sns_topic" "glacier_notifications" {
  name = "glacier-sns-topic"
}

# IAM Policy Document for Glacier Vault access
data "aws_iam_policy_document" "glacier_access_policy" {
  statement {
    sid    = "add-read-only-perm"
    effect = "Allow"

    principals {
      type        = "*"
      identifiers = ["*"]
    }

    actions = [
      "glacier:InitiateJob",
      "glacier:GetJobOutput",
    ]

    resources = ["arn:aws:glacier:${var.aws_region}:${data.aws_caller_identity.current.account_id}:vaults/MyGlacierVault"]
  }
}

# Create a Glacier Vault for long-term data archiving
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

# Create an S3 bucket for storing data
resource "aws_s3_bucket" "data_bucket" {
  bucket = "my-data-archive-bucket"

  tags = {
    Environment = "Production"
    Purpose     = "DataStorage"
  }
}

# Configure S3 bucket lifecycle to transition objects to Glacier
resource "aws_s3_bucket_lifecycle_configuration" "data_bucket_lifecycle" {
  bucket = aws_s3_bucket.data_bucket.id

  rule {
    id     = "TransitionToGlacier"
    status = "Enabled"

    filter {
      object_size_greater_than = 128000 # Allow objects larger than 128 KB
    }

    transition {
      days          = 30
      storage_class = "GLACIER"
    }
  }
}

# Retrieve AWS account ID for policy reference
data "aws_caller_identity" "current" {}

# Define variables with default values
variable "aws_region" {
  default = "us-east-1"
}