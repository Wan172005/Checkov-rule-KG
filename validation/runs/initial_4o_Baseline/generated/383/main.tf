provider "aws" {
  region = "us-east-1"
}

resource "aws_sns_topic" "glacier_notification" {
  name = "glacier-notification-topic"
}

resource "aws_s3_glacier_vault" "example_vault" {
  vault_name = "example-glacier-vault"
  
  notification {
    sns_topic = aws_sns_topic.glacier_notification.arn
    events    = ["RESTORE_COMPLETED", "VAULT_NOTIFICATION"]
  }
}

output "sns_topic_arn" {
  value = aws_sns_topic.glacier_notification.arn
}

output "glacier_vault_name" {
  value = aws_s3_glacier_vault.example_vault.vault_name
}