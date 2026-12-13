provider "aws" {
  region = "us-east-1"
}

# Create an S3 Glacier Vault
resource "aws_glacier_vault" "example" {
  name = "example-glacier-vault"

  tags = {
    Environment = "Production"
    Project     = "GlacierVaultWithLock"
  }
}

# Define the IAM policy for the Vault Lock
data "aws_iam_policy_document" "vault_lock_policy" {
  statement {
    actions   = ["glacier:DeleteArchive"]
    effect    = "Deny"
    resources = [aws_glacier_vault.example.arn]

    condition {
      test     = "NumericLessThanEquals"
      variable = "glacier:ArchiveAgeinDays"
      values   = ["365"]
    }
  }
}

# Apply the Vault Lock policy
resource "aws_glacier_vault_lock" "example" {
  vault_name    = aws_glacier_vault.example.name
  policy        = data.aws_iam_policy_document.vault_lock_policy.json
  complete_lock = false # Set to true after testing the policy
}