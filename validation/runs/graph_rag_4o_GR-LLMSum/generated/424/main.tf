provider "aws" {
  region = "us-west-2"
}

# Create an Elastic File System (EFS)
resource "aws_efs_file_system" "example" {
  creation_token = "example-efs"
  encrypted      = true

  tags = {
    Name = "example-efs"
  }
}

# Create a Backup Vault to store backups
resource "aws_backup_vault" "example" {
  name = "example-backup-vault"

  tags = {
    Name = "example-backup-vault"
  }
}

# Create a Backup Plan for the EFS
resource "aws_backup_plan" "example" {
  name = "example-backup-plan"

  rule {
    rule_name         = "daily-backup"
    target_vault_name = aws_backup_vault.example.name
    schedule          = "cron(0 12 * * ? *)" # Daily at 12:00 UTC

    lifecycle {
      delete_after = 30 # Retain backups for 30 days
    }
  }

  tags = {
    Name = "example-backup-plan"
  }
}

# Create a Backup Selection to associate the EFS with the Backup Plan
resource "aws_backup_selection" "example" {
  name          = "example-backup-selection"
  iam_role_arn  = aws_iam_role.backup_role.arn
  plan_id       = aws_backup_plan.example.id

  resources = [
    aws_efs_file_system.example.arn
  ]
}

# IAM Role for AWS Backup
resource "aws_iam_role" "backup_role" {
  name = "example-backup-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "backup.amazonaws.com"
        }
      }
    ]
  })
}

# Attach the AWS Backup Service Role Policy to the IAM Role
resource "aws_iam_role_policy_attachment" "backup_policy" {
  role       = aws_iam_role.backup_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSBackupServiceRolePolicyForBackup"
}