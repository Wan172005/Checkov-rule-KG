provider "aws" {
  region = "us-east-1"
}

# Create an SNS Topic for Glacier Vault notifications
resource "aws_sns_topic" "glacier_notifications" {
  name = "glacier-sns-topic"
}

# Define an IAM policy document for Glacier Vault access
data "aws_iam_policy_document" "glacier_access_policy" {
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
      "glacier:DeleteArchive",
      "glacier:ListVaults",
      "glacier:DescribeVault",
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

  access_policy = data.aws_iam_policy_document.glacier_access_policy.json

  tags = {
    Environment = "Production"
    Project     = "GlacierVaultLock"
  }
}

# Define an IAM policy document for the Vault Lock
data "aws_iam_policy_document" "vault_lock_policy" {
  statement {
    sid    = "EnforceVaultLock"
    effect = "Deny"

    principals {
      type        = "*"
      identifiers = ["*"]
    }

    actions = [
      "glacier:DeleteArchive",
      "glacier:DeleteVault",
    ]

    resources = ["arn:aws:glacier:us-east-1:123456789012:vaults/MyGlacierVault"]
  }
}

# Apply the Vault Lock to the Glacier Vault
resource "aws_glacier_vault_lock" "my_glacier_vault_lock" {
  complete_lock = true
  policy        = data.aws_iam_policy_document.vault_lock_policy.json
  vault_name    = aws_glacier_vault.my_glacier_vault.name
}