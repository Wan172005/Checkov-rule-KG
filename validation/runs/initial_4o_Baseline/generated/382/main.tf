provider "aws" {
  region = "us-west-2"
}

resource "aws_s3_glacier_vault" "example" {
  vault_name = "example-vault"
}

resource "aws_sns_topic" "vault_notifications" {
  name = "vault-notifications"
}

resource "aws_s3_glacier_vault_notification" "example" {
  vault_name = aws_s3_glacier_vault.example.vault_name
  sns_topic   = aws_sns_topic.vault_notifications.arn
  events      = ["S3:GlacierVaultAccessed", "S3:GlacierVaultInventory"]
}

output "vault_arn" {
  value = aws_s3_glacier_vault.example.arn
}

output "sns_topic_arn" {
  value = aws_sns_topic.vault_notifications.arn
}