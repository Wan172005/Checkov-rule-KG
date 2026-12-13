provider "aws" {
  region = "us-east-1"
}

# Create an SNS Topic for Glacier Vault notifications
resource "aws_sns_topic" "glacier_notifications" {
  name = "glacier-notifications-topic"
}

# Define IAM policy for the SNS Topic to allow Glacier Vault to publish notifications
data "aws_iam_policy_document" "sns_policy" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["glacier.amazonaws.com"]
    }

    actions   = ["SNS:Publish"]
    resources = [aws_sns_topic.glacier_notifications.arn]
  }
}

# Attach the policy to the SNS Topic
resource "aws_sns_topic_policy" "glacier_notifications_policy" {
  arn    = aws_sns_topic.glacier_notifications.arn
  policy = data.aws_iam_policy_document.sns_policy.json
}

# Create the Glacier Vault
resource "aws_glacier_vault" "my_glacier_vault" {
  name = "my-glacier-vault"

  # Configure notifications for the Glacier Vault
  notification {
    sns_topic = aws_sns_topic.glacier_notifications.arn
    events    = ["ArchiveRetrievalCompleted", "InventoryRetrievalCompleted"]
  }

  # Add tags to the Glacier Vault
  tags = {
    Environment = "Production"
    Project     = "GlacierVaultNotifications"
  }
}