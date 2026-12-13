# Provider Configuration
provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

# SNS Topic for Notifications
resource "aws_sns_topic" "glacier_notifications" {
  name = "glacier-archive-retrieval-notifications"
}

# IAM Policy Document for Glacier Vault Access
data "aws_iam_policy_document" "glacier_access_policy" {
  statement {
    sid    = "AllowArchiveRetrievalNotifications"
    effect = "Allow"

    principals {
      type        = "*"
      identifiers = ["*"]
    }

    actions = [
      "glacier:InitiateJob",
      "glacier:GetJobOutput",
    ]

    resources = ["arn:aws:glacier:${var.aws_region}:${data.aws_caller_identity.current.account_id}:vaults/${aws_glacier_vault.glacier_vault.name}"]
  }
}

# Glacier Vault
resource "aws_glacier_vault" "glacier_vault" {
  name = "my-glacier-vault"

  notification {
    sns_topic = aws_sns_topic.glacier_notifications.arn
    events    = ["ArchiveRetrievalCompleted"]
  }

  access_policy = data.aws_iam_policy_document.glacier_access_policy.json

  tags = {
    Environment = "Production"
    Purpose     = "Archive Storage"
  }
}

# Variables
variable "aws_region" {
  default = "us-east-1"
}

# Data Source to Get AWS Account ID
data "aws_caller_identity" "current" {}