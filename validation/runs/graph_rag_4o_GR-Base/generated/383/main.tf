provider "aws" {
  region = "us-east-1"
}

# Create an SNS Topic for Glacier notifications
resource "aws_sns_topic" "glacier_notifications" {
  name = "glacier-notifications-topic"
}

# IAM Policy Document for Glacier Vault to publish notifications to SNS
data "aws_iam_policy_document" "glacier_sns_policy" {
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
  policy = data.aws_iam_policy_document.glacier_sns_policy.json
}

# Create the Glacier Vault
resource "aws_glacier_vault" "my_glacier_vault" {
  name = "my-glacier-vault"

  notification {
    sns_topic = aws_sns_topic.glacier_notifications.arn
    events    = ["ArchiveRetrievalCompleted", "InventoryRetrievalCompleted"]
  }

  tags = {
    Environment = "Production"
    Project     = "GlacierIntegration"
  }
}