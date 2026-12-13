# Provider Configuration
provider "aws" {
  region = "us-east-1"
}

# IAM Policy Document for Glacier Vault Access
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
      "glacier:ListVaults",
      "glacier:DescribeVault",
    ]

    resources = ["arn:aws:glacier:${var.aws_region}:${data.aws_caller_identity.current.account_id}:vaults/${var.vault_name}"]
  }
}

# Glacier Vault Creation
resource "aws_glacier_vault" "example" {
  name          = var.vault_name
  access_policy = data.aws_iam_policy_document.glacier_access_policy.json

  tags = {
    Environment = "Production"
    Project     = "GlacierVaultLock"
  }
}

# Glacier Vault Lock
resource "aws_glacier_vault_lock" "example" {
  vault_name    = aws_glacier_vault.example.name
  policy        = data.aws_iam_policy_document.glacier_access_policy.json
  complete_lock = true
}

# Variables
variable "vault_name" {
  default = "example-glacier-vault"
}

variable "aws_region" {
  default = "us-east-1"
}