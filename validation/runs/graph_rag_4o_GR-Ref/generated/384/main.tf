# Configure the AWS provider
provider "aws" {
  region = "us-east-1"
}

# Create an SNS topic for Glacier notifications (optional)
resource "aws_sns_topic" "glacier_notifications" {
  name = "glacier-notifications-topic"
}

# Define the IAM policy document for the Glacier vault access policy
data "aws_iam_policy_document" "glacier_vault_policy" {
  statement {
    sid    = "AllowVaultAccess"
    effect = "Allow"

    principals {
      type        = "*"
      identifiers = ["*"]
    }

    actions = [
      "glacier:InitiateJob",
      "glacier:GetJobOutput",
      "glacier:ListJobs",
      "glacier:DescribeVault",
    ]

    resources = ["arn:aws:glacier:us-east-1:${data.aws_caller_identity.current.account_id}:vaults/MyGlacierVault"]
  }
}

# Create the Glacier vault
resource "aws_glacier_vault" "my_glacier_vault" {
  name = "MyGlacierVault"

  # Attach the access policy
  access_policy = data.aws_iam_policy_document.glacier_vault_policy.json

  # Optional: Configure notifications for the vault
  notification {
    sns_topic = aws_sns_topic.glacier_notifications.arn
    events    = ["ArchiveRetrievalCompleted", "InventoryRetrievalCompleted"]
  }

  # Add tags to the Glacier vault
  tags = {
    Environment = "Production"
    Project     = "GlacierVaultSetup"
  }
}

# Data source to retrieve the current AWS account ID
data "aws_caller_identity" "current" {}