provider "aws" {
  region = "us-east-1"
}

# Define the IAM policy document for the Glacier vault
data "aws_iam_policy_document" "glacier_access_policy" {
  statement {
    sid    = "AllowReadAccess"
    effect = "Allow"

    principals {
      type        = "AWS"
      identifiers = ["arn:aws:iam::123456789012:root"] # Replace with your AWS account ID or IAM principal
    }

    actions = [
      "glacier:InitiateJob",
      "glacier:GetJobOutput",
      "glacier:ListJobs",
    ]

    resources = ["arn:aws:glacier:us-east-1:123456789012:vaults/MyGlacierVault"] # Replace with your vault ARN
  }
}

# Create the Glacier vault
resource "aws_glacier_vault" "my_glacier_vault" {
  name = "MyGlacierVault"

  access_policy = data.aws_iam_policy_document.glacier_access_policy.json

  tags = {
    Environment = "Production"
    Project     = "GlacierVaultLock"
  }
}

# Lock the policy for the Glacier vault
resource "aws_glacier_vault_lock" "my_glacier_vault_lock" {
  vault_name    = aws_glacier_vault.my_glacier_vault.name
  policy        = data.aws_iam_policy_document.glacier_access_policy.json
  complete_lock = true
}