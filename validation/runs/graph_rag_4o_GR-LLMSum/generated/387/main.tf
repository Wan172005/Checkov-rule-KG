provider "aws" {
  region = "us-east-1"
}

# Create an SNS Topic for Glacier notifications
resource "aws_sns_topic" "glacier_notifications" {
  name = "glacier-archive-retrieval-topic"
}

# Define an IAM policy document for Glacier vault access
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

    resources = ["arn:aws:glacier:us-east-1:123456789012:vaults/MyGlacierVault"]
  }
}

# Create the Glacier Vault with notification configuration
resource "aws_glacier_vault" "my_glacier_vault" {
  name = "MyGlacierVault"

  # Notification block to send notifications for archive retrieval completion
  notification {
    sns_topic = aws_sns_topic.glacier_notifications.arn
    events    = ["ArchiveRetrievalCompleted"]
  }

  # Attach the IAM policy document
  access_policy = data.aws_iam_policy_document.glacier_access_policy.json

  # Tags for the Glacier Vault
  tags = {
    Environment = "Production"
    Purpose     = "ArchiveStorage"
  }
}