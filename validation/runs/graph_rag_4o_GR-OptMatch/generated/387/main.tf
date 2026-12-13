provider "aws" {
  region = "us-east-1"
}

# Create an SNS Topic for Glacier Vault Notifications
resource "aws_sns_topic" "glacier_notifications" {
  name = "glacier-archive-retrieval-notifications"
}

# Define an IAM Policy Document for Glacier Vault to Publish to SNS
data "aws_iam_policy_document" "glacier_to_sns" {
  statement {
    sid    = "AllowGlacierToPublishToSNS"
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["glacier.amazonaws.com"]
    }

    actions = ["sns:Publish"]

    resources = [aws_sns_topic.glacier_notifications.arn]
  }
}

# Create the Glacier Vault
resource "aws_glacier_vault" "example_vault" {
  name = "example-glacier-vault"

  # Configure Notifications for Archive Retrieval Completed
  notification {
    sns_topic = aws_sns_topic.glacier_notifications.arn
    events    = ["ArchiveRetrievalCompleted"]
  }

  # Attach the Access Policy to Allow Glacier to Publish to SNS
  access_policy = data.aws_iam_policy_document.glacier_to_sns.json

  # Optional Tags for Resource Management
  tags = {
    Environment = "Production"
    Purpose     = "ArchiveNotifications"
  }
}