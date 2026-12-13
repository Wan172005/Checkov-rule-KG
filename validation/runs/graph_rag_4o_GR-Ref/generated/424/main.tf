provider "aws" {
  region = "us-west-2"
}

# Create an AWS Backup Vault
resource "aws_backup_vault" "example" {
  name        = "example_backup_vault"
  force_destroy = true

  tags = {
    Name = "example_backup_vault"
  }
}

# Create an AWS EFS File System
resource "aws_efs_file_system" "example" {
  creation_token = "example-efs"
  encrypted      = true
  performance_mode = "generalPurpose"
  throughput_mode  = "bursting"

  lifecycle_policy {
    transition_to_ia = "AFTER_30_DAYS"
  }

  tags = {
    Name = "example-efs"
  }
}

# Create an AWS Backup Plan for the EFS File System
resource "aws_backup_plan" "example" {
  name = "example_backup_plan"

  rule {
    rule_name         = "daily-backup-rule"
    target_vault_name = aws_backup_vault.example.name
    schedule          = "cron(0 12 * * ? *)" # Daily backups at 12:00 UTC

    lifecycle {
      delete_after = 30 # Retain backups for 30 days
    }
  }

  advanced_backup_setting {
    backup_options = {
      WindowsVSS = "disabled"
    }
    resource_type = "EFS"
  }

  tags = {
    Name = "example_backup_plan"
  }
}

# Create an AWS Backup Selection to include the EFS File System
resource "aws_backup_selection" "example" {
  iam_role_arn = aws_iam_role.backup_role.arn
  name         = "example_backup_selection"
  plan_id      = aws_backup_plan.example.id

  resources = [
    aws_efs_file_system.example.arn
  ]
}

# IAM Role for AWS Backup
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
}

resource "aws_iam_policy_attachment" "backup_policy_attachment" {
  name       = "backup-policy-attachment"
  roles      = [aws_iam_role.backup_role.name]
  policy_arn = "arn:aws:iam::aws:policy/AWSBackupServiceRolePolicyForBackup"
}