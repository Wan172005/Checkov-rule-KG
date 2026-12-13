provider "aws" {
  region = "us-west-2"
}

resource "aws_s3_glacier_vault" "example" {
  vault_name = "my-glacier-vault"

  tags = {
    Name        = "My Glacier Vault"
    Environment = "Production"
  }
}

resource "aws_s3_glacier_vault_lock" "example" {
  vault_name = aws_s3_glacier_vault.example.vault_name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "DENY"
        Principal = "*"
        Action = "glacier:AbortVaultLock"
        Resource = "${aws_s3_glacier_vault.example.arn}"
        Condition = {
          StringEquals = {
            "glacier:VaultLockId" = aws_s3_glacier_vault.example.vault_name
          }
        }
      }
    ]
  })
}