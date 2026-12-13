# Configure the AWS provider
provider "aws" {
  region = "us-east-1"
}

# Define the access policy for the Glacier vault
data "aws_iam_policy_document" "glacier_access_policy" {
  statement {
    sid    = "AllowReadAccess"
    effect = "Allow"

    principals {
      type        = "*"
      identifiers = ["*"]
    }

    actions = [
      "glacier:InitiateJob",
      "glacier:GetJobOutput",
      "glacier:ListJobs",
      "glacier:DescribeVault",
    ]

    resources = ["arn:aws:glacier:us-east-1:${data.aws_caller_identity.current.account_id}:vaults/MyGlacierVault"]
  }
}

# Retrieve the current AWS account ID
data "aws_caller_identity" "current" {}

# Create the Glacier vault
resource "aws_glacier_vault" "my_glacier_vault" {
  name          = "MyGlacierVault"
  access_policy = data.aws_iam_policy_document.glacier_access_policy.json

  tags = {
    Environment = "Production"
    Project     = "GlacierVaultSetup"
  }
}