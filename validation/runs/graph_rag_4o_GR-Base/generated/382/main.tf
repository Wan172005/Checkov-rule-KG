provider "aws" {
  region = "us-east-1"
}

# Create an SNS topic for Glacier notifications
resource "aws_sns_topic" "glacier_notifications" {
  name = "glacier-notifications-topic"
}

# Define an IAM policy document to allow Glacier to publish to the SNS topic
data "aws_iam_policy_document" "glacier_to_sns" {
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

# Attach the policy to the SNS topic
resource "aws_sns_topic_policy" "glacier_notifications_policy" {
  arn    = aws_sns_topic.glacier_notifications.arn
  policy = data.aws_iam_policy_document.glacier_to_sns.json
}

# Create a Glacier vault with notification configuration
resource "aws_glacier_vault" "example_vault" {
  name = "example-glacier-vault"

  notification {
    sns_topic = aws_sns_topic.glacier_notifications.arn
    events    = ["ArchiveRetrievalCompleted", "InventoryRetrievalCompleted"]
  }

  tags = {
    Environment = "Production"
    Project     = "GlacierVaultWithNotifications"
  }
}