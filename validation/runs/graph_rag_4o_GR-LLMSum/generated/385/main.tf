provider "aws" {
  region = "us-east-1"
}

# Define an IAM policy for the Glacier Vault Lock
data "aws_iam_policy_document" "glacier_vault_lock_policy" {
  statement {
    sid    = "AllowVaultLockActions"
    effect = "Allow"

    actions = [
      "glacier:DeleteArchive",
      "glacier:InitiateJob",
      "glacier:GetJobOutput",
      "glacier:AbortMultipartUpload",
      "glacier:CompleteMultipartUpload",
      "glacier:ListMultipartUploads",
      "glacier:ListParts",
      "glacier:UploadArchive"
    ]

    resources = ["arn:aws:glacier:us-east-1:123456789012:vaults/MyGlacierVault"]
  }
}

# Create the Glacier Vault
resource "aws_glacier_vault" "my_glacier_vault" {
  name = "MyGlacierVault"

  notification {
    sns_topic = aws_sns_topic.glacier_notifications.arn
    events    = ["ArchiveRetrievalCompleted", "InventoryRetrievalCompleted"]
  }

  access_policy = data.aws_iam_policy_document.glacier_vault_lock_policy.json

  tags = {
    Environment = "Production"
    Project     = "GlacierVaultLock"
  }
}

# Create an SNS topic for notifications
resource "aws_sns_topic" "glacier_notifications" {
  name = "glacier-notifications-topic"
}

# Apply the Vault Lock
resource "aws_glacier_vault_lock" "my_glacier_vault_lock" {
  vault_name    = aws_glacier_vault.my_glacier_vault.name
  complete_lock = true
  policy        = data.aws_iam_policy_document.glacier_vault_lock_policy.json
}