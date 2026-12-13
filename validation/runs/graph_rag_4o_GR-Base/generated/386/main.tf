provider "aws" {
  region = "us-east-1"
}

# Define the Glacier Vault
resource "aws_glacier_vault" "example_vault" {
  name = "example-vault"

  tags = {
    Environment = "Production"
    Project     = "GlacierVaultLock"
  }
}

# Define the IAM policy for the Glacier Vault
data "aws_iam_policy_document" "example_policy" {
  statement {
    actions   = ["glacier:DeleteArchive"]
    effect    = "Deny"
    resources = [aws_glacier_vault.example_vault.arn]

    condition {
      test     = "NumericLessThanEquals"
      variable = "glacier:ArchiveAgeinDays"
      values   = ["365"]
    }
  }
}

# Lock the policy for the Glacier Vault
resource "aws_glacier_vault_lock" "example_vault_lock" {
  complete_lock = true
  policy        = data.aws_iam_policy_document.example_policy.json
  vault_name    = aws_glacier_vault.example_vault.name
}