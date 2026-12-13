provider "aws" {
  region = "us-east-1"
}

resource "aws_efs_file_system" "example" {
  creation_token = "example-efs"

  lifecycle_policy {
    transition_to_ia = "AFTER_30_DAYS"
  }

  tags = {
    Name = "example-efs"
  }
}

resource "aws_efs_backup_policy" "example" {
  file_system_id = aws_efs_file_system.example.id

  backup_policy {
    status = "ENABLED"
  }
}

resource "aws_backup_plan" "example" {
  name = "example-backup-plan"

  rule {
    rule_name         = "daily-backup"
    target_vault_id  = aws_backup_vault.example.id
    schedule         = "cron(0 12 * * ? *)"
    lifecycle {
      delete_after = 30
    }

    recovery_point_tags = {
      Name = "example-backup"
    }
  }
}

resource "aws_backup_vault" "example" {
  name = "example-backup-vault"

  tags = {
    Name = "example-backup-vault"
  }
}

resource "aws_backup_selection" "example" {
  name            = "example-backup-selection"
  backup_plan_id = aws_backup_plan.example.id

  resources = [aws_efs_file_system.example.arn]
}