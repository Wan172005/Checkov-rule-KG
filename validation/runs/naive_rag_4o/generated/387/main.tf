provider "aws" {
  region = "us-east-1"
}

# Create an SNS Topic for notifications
resource "aws_sns_topic" "glacier_notifications" {
  name = "glacier-archive-retrieval-notifications"
}

# Create an IAM policy document for the Glacier Vault
data "aws_iam_policy_document" "glacier_vault_policy" {
  statement {
    sid    = "AllowArchiveRetrieval"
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

# Create the Glacier Vault
resource "aws_glacier_vault" "archive_vault" {
  name = "archive-vault"

  # Notification configuration for the Glacier Vault
  notification {
    sns_topic = aws_sns_topic.glacier_notifications.arn
    events    = ["ArchiveRetrievalCompleted"]
  }

  # Attach the access policy
  access_policy = data.aws_iam_policy_document.glacier_vault_policy.json

  # Add tags for identification
  tags = {
    Environment = "Production"
    Purpose     = "ArchiveStorage"
  }
}

# Data source to get the current AWS account ID
data "aws_caller_identity" "current" {}

# Variable for AWS region
variable "aws_region" {
  default = "us-east-1"
}