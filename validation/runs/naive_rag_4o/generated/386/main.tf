terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

# Define the IAM policy document for the Glacier Vault
data "aws_iam_policy_document" "glacier_access_policy" {
  statement {
    actions   = ["glacier:DeleteArchive"]
    effect    = "Deny"
    resources = ["arn:aws:glacier:us-east-1:123456789012:vaults/MyGlacierVault"]

    condition {
      test     = "NumericLessThanEquals"
      variable = "glacier:ArchiveAgeinDays"
      values   = ["365"]
    }
  }
}

# Create the Glacier Vault
resource "aws_glacier_vault" "my_glacier_vault" {
  name = "MyGlacierVault"

  tags = {
    Environment = "Production"
    Project     = "GlacierVaultLock"
  }
}

# Lock the policy for the Glacier Vault
resource "aws_glacier_vault_lock" "my_glacier_vault_lock" {
  complete_lock = true
  policy        = data.aws_iam_policy_document.glacier_access_policy.json
  vault_name    = aws_glacier_vault.my_glacier_vault.name
}