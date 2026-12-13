provider "aws" {
  region = "us-east-1"
}

# Create an SNS Topic for Glacier notifications
resource "aws_sns_topic" "glacier_notifications" {
  name = "glacier-archive-retrieval-notifications"
}

# IAM Policy Document for Glacier to publish notifications to the SNS Topic
data "aws_iam_policy_document" "glacier_notification_policy" {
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
  policy = data.aws_iam_policy_document.glacier_notification_policy.json
}

# Create the Glacier Vault with notification configuration
resource "aws_glacier_vault" "my_archive_vault" {
  name = "MyArchiveVault"

  notification {
    sns_topic = aws_sns_topic.glacier_notifications.arn
    events    = ["ArchiveRetrievalCompleted"]
  }

  tags = {
    Environment = "Production"
    Purpose     = "ArchiveStorage"
  }
}