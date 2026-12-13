provider "aws" {
  region = "us-west-2"
}

resource "aws_efs_file_system" "example" {
  creation_token = "my-efs-with-backup"
  encrypted      = true

  tags = {
    Name = "MyEFSWithBackup"
  }
}

resource "aws_backup_vault" "example" {
  name = "my-efs-backup-vault"

  tags = {
    Name = "MyEFSBackupVault"
  }
}

resource "aws_backup_plan" "example" {
  name = "my-efs-backup-plan"

  rule {
    rule_name         = "daily-efs-backup-rule"
    target_vault_name = aws_backup_vault.example.name
    schedule          = "cron(0 12 * * ? *)" # Daily at 12:00 UTC

    lifecycle {
      delete_after = 30 # Retain backups for 30 days
    }
  }

  tags = {
    Name = "MyEFSBackupPlan"
  }
}

resource "aws_backup_selection" "example" {
  iam_role_arn = aws_iam_role.backup_role.arn
  name         = "efs-backup-selection"
  plan_id      = aws_backup_plan.example.id

  resources = [
    aws_efs_file_system.example.arn
  ]
}

resource "aws_iam_role" "backup_role" {
  name = "backup-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Effect    = "Allow"
        Principal = {
          Service = "backup.amazonaws.com"
        }
      }
    ]
  })

  tags = {
    Name = "BackupRole"
  }
}

resource "aws_iam_policy_attachment" "backup_policy" {
  name       = "backup-policy-attachment"
  roles      = [aws_iam_role.backup_role.name]
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSBackupServiceRolePolicyForBackup"
}