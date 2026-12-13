provider "aws" {
  region = "us-west-2"
}

resource "aws_iam_policy" "glacier_access_policy" {
  name        = "GlacierAccessPolicy"
  description = "IAM policy for accessing the Glacier vault"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "glacier:CreateVault",
          "glacier:DeleteVault",
          "glacier:DescribeVault",
          "glacier:ListVaults",
          "glacier:InitiateVaultLock",
          "glacier:CompleteVaultLock",
          "glacier:AbortVaultLock"
        ]
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_role" "glacier_role" {
  name = "GlacierRole"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
        Effect = "Allow"
        Sid    = "
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "attach_glacier_policy" {
  policy_arn = aws_iam_policy.glacier_access_policy.arn
  role       = aws_iam_role.glacier_role.name
}

resource "aws_glacier_vault" "my_glacier_vault" {
  name          = "my-glacier-vault"
  account_id    = data.aws_caller_identity.current.account_id
  region        = "us-west-2"
  access_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          AWS = aws_iam_role.glacier_role.arn
        }
        Action = "glacier:DescribeVault"
        Resource = "*"
      }
    ]
  })
}

data "aws_caller_identity" "current" {}