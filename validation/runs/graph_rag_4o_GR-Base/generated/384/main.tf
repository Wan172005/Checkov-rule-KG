# Configure the AWS provider
provider "aws" {
  region = "us-east-1"
}

# Create an SNS topic for Glacier notifications
resource "aws_sns_topic" "glacier_notifications" {
  name = "glacier-notifications-topic"
}

# Define the access policy for the Glacier Vault
data "aws_iam_policy_document" "glacier_access_policy" {
  statement {
    sid    = "AllowReadOnlyAccess"
    effect = "Allow"

    principals {
      type        = "*"
      identifiers = ["*"]
    }

    actions = [
      "glacier:InitiateJob",
      "glacier:GetJobOutput",
    ]

    resources = ["arn:aws:glacier:us-east-1:${data.aws_caller_identity.current.account_id}:vaults/MyGlacierVault"]
  }
}

# Retrieve the current AWS account ID
data "aws_caller_identity" "current" {}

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

  # Add tags to the vault
  tags = {
    Environment = "Production"
    Project     = "DataArchival"
  }
}