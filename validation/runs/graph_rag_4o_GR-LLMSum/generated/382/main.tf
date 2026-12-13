provider "aws" {
  region = "us-east-1"
}

# Create an SNS Topic for Glacier Vault Notifications
resource "aws_sns_topic" "glacier_notifications" {
  name = "glacier-vault-notifications"
}

# Define an IAM Policy for the Glacier Vault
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

    resources = ["arn:aws:glacier:us-east-1:123456789012:vaults/MyGlacierVault"]
  }
}

# Create the Glacier Vault
resource "aws_glacier_vault" "my_glacier_vault" {
  name = "MyGlacierVault"

  # Configure notifications for the vault
  notification {
    sns_topic = aws_sns_topic.glacier_notifications.arn
    events    = ["ArchiveRetrievalCompleted", "InventoryRetrievalCompleted"]
  }

  # Attach the access policy to the vault
  access_policy = data.aws_iam_policy_document.glacier_access_policy.json

  # Add tags for identification
  tags = {
    Environment = "Production"
    Service     = "Glacier"
  }
}