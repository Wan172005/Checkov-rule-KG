provider "aws" {
  region = "us-west-2"
}

resource "aws_s3_glacier_vault" "example" {
  name              = "example-glacier-vault"
  account_id       = "YOUR_AWS_ACCOUNT_ID"
  vault_uri        = "https://glacier.us-west-2.amazonaws.com/YOUR_AWS_ACCOUNT_ID/vaults/example-glacier-vault"
}

resource "aws_iam_role" "data_lifecycle_manager_role" {
  name = "data-lifecycle-manager-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "dlm.amazonaws.com"
      }
      Action = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_policy" "glacier_access_policy" {
  name        = "glacier-access-policy"
  description = "Policy to allow access to Glacier Vault"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Action = [
        "glacier:CreateVault",
        "glacier:DescribeVault",
        "glacier:ListVaults",
        "glacier:DeleteVault",
        "glacier:InitiateJob",
        "glacier:GetJobOutput",
        "glacier:ListJobs"
      ]
      Resource = "*"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "attach_glacier_access" {
  policy_arn = aws_iam_policy.glacier_access_policy.arn
  role       = aws_iam_role.data_lifecycle_manager_role.name
}

resource "aws_dlm_lifecycle_policy" "example" {
  description = "Example DLM policy for Glacier Vault"
  execution_role_arn = aws_iam_role.data_lifecycle_manager_role.arn
  state = "ENABLED"

  policy_details {
    resource_types = ["S3"]
    schedule {
      name = "Daily Backup"
      frequency = "DAILY"

      retain_rule {
        count = 7
      }
    }
    parameters {
      vault_arn = aws_s3_glacier_vault.example.vault_uri
    }
  }
}