provider "aws" {
  region = "us-east-1" # Specify the desired AWS region
}

# Create an SNS Topic for Glacier notifications
resource "aws_sns_topic" "glacier_notifications" {
  name = "glacier-notifications-topic"
}

# Define an IAM policy document for the Glacier vault
data "aws_iam_policy_document" "glacier_access_policy" {
  statement {
    sid    = "AllowGlacierJobActions"
    effect = "Allow"

    principals {
      type        = "*"
      identifiers = ["*"]
    }

    actions = [
      "glacier:InitiateJob",
      "glacier:GetJobOutput",
    ]

    resources = ["arn:aws:glacier:us-east-1:123456789012:vaults/MyGlacierVault"] # Replace with your AWS account ID
  }
}

# Create the Glacier Vault
resource "aws_glacier_vault" "my_glacier_vault" {
  name = "MyGlacierVault"

  # Notification block to integrate with SNS
  notification {
    sns_topic = aws_sns_topic.glacier_notifications.arn
    events    = ["ArchiveRetrievalCompleted", "InventoryRetrievalCompleted"]
  }

  # Attach the access policy to the Glacier vault
  access_policy = data.aws_iam_policy_document.glacier_access_policy.json

  # Optional tags for the Glacier vault
  tags = {
    Environment = "Production"
    Project     = "GlacierIntegration"
  }
}