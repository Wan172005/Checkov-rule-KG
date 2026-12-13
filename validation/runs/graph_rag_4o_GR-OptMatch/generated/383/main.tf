provider "aws" {
  region = "us-east-1"
}

# Create an SNS Topic
resource "aws_sns_topic" "glacier_notifications" {
  name = "glacier-notifications-topic"
}

# Define an IAM Policy for the SNS Topic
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
resource "aws_sns_topic_policy" "sns_topic_policy" {
  arn    = aws_sns_topic.glacier_notifications.arn
  policy = data.aws_iam_policy_document.sns_policy.json
}

# Create the Glacier Vault
resource "aws_glacier_vault" "example_vault" {
  name = "example-glacier-vault"

  # Notification block to integrate with SNS
  notification {
    sns_topic = aws_sns_topic.glacier_notifications.arn
    events    = ["ArchiveRetrievalCompleted", "InventoryRetrievalCompleted"]
  }

  # Optional tags for resource management
  tags = {
    Environment = "Production"
    Project     = "GlacierIntegration"
  }
}