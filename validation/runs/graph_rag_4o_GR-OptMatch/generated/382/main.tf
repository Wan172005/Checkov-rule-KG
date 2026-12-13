provider "aws" {
  region = "us-east-1"
}

# Create an SNS Topic for Glacier Vault Notifications
resource "aws_sns_topic" "glacier_notifications" {
  name = "glacier-vault-notifications"
}

# Define the SNS Topic Policy to allow Glacier to publish notifications
data "aws_iam_policy_document" "sns_topic_policy" {
  statement {
    effect = "Allow"

    principals {
      type        = "*"
      identifiers = ["*"]
    }

    actions = [
      "SNS:Publish"
    ]

    resources = [
      aws_sns_topic.glacier_notifications.arn
    ]
  }
}

resource "aws_sns_topic_policy" "glacier_notifications_policy" {
  arn    = aws_sns_topic.glacier_notifications.arn
  policy = data.aws_iam_policy_document.sns_topic_policy.json
}

# Define the Glacier Vault
resource "aws_glacier_vault" "example_vault" {
  name = "example-glacier-vault"

  # Notification configuration for the Glacier Vault
  notification {
    sns_topic = aws_sns_topic.glacier_notifications.arn
    events    = ["ArchiveRetrievalCompleted", "InventoryRetrievalCompleted"]
  }

  # Optional: Access policy for the Glacier Vault
  access_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "AllowVaultAccess"
        Effect    = "Allow"
        Principal = "*"
        Action    = [
          "glacier:InitiateJob",
          "glacier:GetJobOutput",
          "glacier:DescribeVault"
        ]
        Resource = "arn:aws:glacier:${var.aws_region}:${data.aws_caller_identity.current.account_id}:vaults/example-glacier-vault"
      }
    ]
  })

  tags = {
    Environment = "Production"
    Name        = "ExampleGlacierVault"
  }
}

# Data source to get the current AWS account ID
data "aws_caller_identity" "current" {}

# Variable for AWS region
variable "aws_region" {
  default = "us-east-1"
}