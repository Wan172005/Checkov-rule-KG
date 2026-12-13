provider "aws" {
  region = "us-east-1"  # specify the region of your choice
}

resource "aws_iam_role" "glacier_vault_role" {
  name = "glacier_vault_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "glacier.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_glacier_vault" "my_glacier_vault" {
  name              = "my-glacier-vault"
  access_policy     = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          AWS = aws_iam_role.glacier_vault_role.arn
        }
        Action = "glacier:PutVaultAccessPolicy"
        Resource = "*"
      }
    ]
  })
}