provider "aws" {
  region = "us-east-1"
}

data "aws_iam_policy_document" "vault_access_policy" {
  statement {
    actions = ["glacier:DescribeVault", "glacier:InitiateVaultLock", "glacier:GetVaultLock"]
    resources = ["arn:aws:glacier:us-east-1:ACCOUNT_ID:vaults/my-vault"]
    effect = "Allow"
    
    principal {
      type = "AWS"
      identifiers = ["arn:aws:iam::ACCOUNT_ID:role/my-vault-access-role"]
    }
  }
}

resource "aws_glacier_vault" "my_vault" {
  name        = "my-vault"
  account_id  = "ACCOUNT_ID"
  tags        = {
    Name = "My Glacier Vault"
  }
}

resource "aws_glacier_vault_lock" "vault_lock" {
  vault_name = aws_glacier_vault.my_vault.name

  policy     = data.aws_iam_policy_document.vault_access_policy.json
}

resource "aws_iam_role" "vault_access_role" {
  name               = "my-vault-access-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Principal = {
        Service = "glacier.amazonaws.com"
      }
      Effect    = "Allow"
      Sid       = "
    }]
  })
}