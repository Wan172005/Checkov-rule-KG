# Provider Configuration
provider "aws" {
  region = "us-east-1"
}

# SNS Topic for Glacier Vault Notifications
resource "aws_sns_topic" "glacier_notifications" {
  name = "glacier-notifications-topic"
}

# IAM Policy Document for Glacier Vault Access
data "aws_iam_policy_document" "glacier_access_policy" {
  statement {
    sid    = "AllowReadAccess"
    effect = "Allow"

    principals {
      type        = "AWS"
      identifiers = ["*"] # Replace with specific AWS account IDs or IAM roles for more restrictive access
    }

    actions = [
      "glacier:InitiateJob",
      "glacier:GetJobOutput",
      "glacier:ListJobs",
      "glacier:DescribeVault",
    ]

    resources = ["arn:aws:glacier:${var.aws_region}:${data.aws_caller_identity.current.account_id}:vaults/${aws_glacier_vault.my_glacier_vault.name}"]
  }
}

# Glacier Vault Resource
resource "aws_glacier_vault" "my_glacier_vault" {
  name = "my-glacier-vault"

  notification {
    sns_topic = aws_sns_topic.glacier_notifications.arn
    events    = ["ArchiveRetrievalCompleted", "InventoryRetrievalCompleted"]
  }

  access_policy = data.aws_iam_policy_document.glacier_access_policy.json

  tags = {
    Environment = "Production"
    Project     = "GlacierVault"
  }
}

# Glacier Vault Lock Resource
resource "aws_glacier_vault_lock" "my_glacier_vault_lock" {
  vault_name    = aws_glacier_vault.my_glacier_vault.name
  complete_lock = true
  policy        = data.aws_iam_policy_document.glacier_access_policy.json
}

# Variables
variable "aws_region" {
  default = "us-east-1"
}

# Data Source for AWS Account ID
data "aws_caller_identity" "current" {}