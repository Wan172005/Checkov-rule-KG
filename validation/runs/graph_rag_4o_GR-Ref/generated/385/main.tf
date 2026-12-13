provider "aws" {
  region = "us-east-1"
}

# Create an SNS Topic for Glacier Vault notifications
resource "aws_sns_topic" "glacier_notifications" {
  name = "glacier-vault-notifications"
}

# Define the IAM policy for the Glacier Vault Lock
data "aws_iam_policy_document" "vault_lock_policy" {
  statement {
    sid    = "VaultLockPolicy"
    effect = "Deny"

    principals {
      type        = "*"
      identifiers = ["*"]
    }

    actions = [
      "glacier:DeleteArchive",
      "glacier:DeleteVault",
      "glacier:DeleteVaultAccessPolicy",
      "glacier:DeleteVaultNotifications",
      "glacier:InitiateJob",
      "glacier:AbortMultipartUpload",
      "glacier:CompleteMultipartUpload"
    ]

    resources = ["arn:aws:glacier:us-east-1:${data.aws_caller_identity.current.account_id}:vaults/MyGlacierVault"]
  }
}

# Create the Glacier Vault
resource "aws_glacier_vault" "my_glacier_vault" {
  name = "MyGlacierVault"

  # Notification configuration
  notification {
    sns_topic = aws_sns_topic.glacier_notifications.arn
    events    = ["ArchiveRetrievalCompleted", "InventoryRetrievalCompleted"]
  }

  # Optional access policy (can be customized as needed)
  access_policy = data.aws_iam_policy_document.vault_lock_policy.json

  tags = {
    Environment = "Production"
    Project     = "GlacierVaultSetup"
  }
}

# Apply the Vault Lock policy to the Glacier Vault
resource "aws_glacier_vault_lock" "my_glacier_vault_lock" {
  vault_name    = aws_glacier_vault.my_glacier_vault.name
  policy        = data.aws_iam_policy_document.vault_lock_policy.json
  complete_lock = true
}

# Data source to retrieve the current AWS account ID
data "aws_caller_identity" "current" {}