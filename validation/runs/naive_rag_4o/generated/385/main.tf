provider "aws" {
  region = "us-east-1"
}

# Create an SNS topic for Glacier Vault notifications
resource "aws_sns_topic" "glacier_notifications" {
  name = "glacier-vault-notifications"
}

# Define an IAM policy for the Glacier Vault
data "aws_iam_policy_document" "glacier_access_policy" {
  statement {
    sid    = "add-read-only-perm"
    effect = "Allow"

    principals {
      type        = "*"
      identifiers = ["*"]
    }

    actions = [
      "glacier:InitiateJob",
      "glacier:GetJobOutput",
    ]

    resources = ["arn:aws:glacier:${var.aws_region}:${data.aws_caller_identity.current.account_id}:vaults/${aws_glacier_vault.my_vault.name}"]
  }
}

# Create the Glacier Vault
resource "aws_glacier_vault" "my_vault" {
  name = "my-glacier-vault"

  notification {
    sns_topic = aws_sns_topic.glacier_notifications.arn
    events    = ["ArchiveRetrievalCompleted", "InventoryRetrievalCompleted"]
  }

  access_policy = data.aws_iam_policy_document.glacier_access_policy.json

  tags = {
    Environment = "Production"
    Purpose     = "Compliance"
  }
}

# Define a Vault Lock policy to enforce compliance rules
data "aws_iam_policy_document" "vault_lock_policy" {
  statement {
    actions   = ["glacier:DeleteArchive"]
    effect    = "Deny"
    resources = [aws_glacier_vault.my_vault.arn]

    condition {
      test     = "NumericLessThanEquals"
      variable = "glacier:ArchiveAgeinDays"
      values   = ["365"]
    }
  }
}

# Apply the Vault Lock policy in testing mode
resource "aws_glacier_vault_lock" "vault_lock" {
  complete_lock = false
  policy        = data.aws_iam_policy_document.vault_lock_policy.json
  vault_name    = aws_glacier_vault.my_vault.name
}

# Data source to retrieve the current AWS account ID
data "aws_caller_identity" "current" {}

# Variable for AWS region
variable "aws_region" {
  default = "us-east-1"
}