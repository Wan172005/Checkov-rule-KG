provider "aws" {
  region = "us-west-2"
}

# Create an AWS Backup Vault
resource "aws_backup_vault" "example" {
  name = "example-backup-vault"
  tags = {
    Name = "example-backup-vault"
  }
}

# Create an AWS EFS File System
resource "aws_efs_file_system" "example" {
  creation_token = "example-efs"
  encrypted      = true
  performance_mode = "generalPurpose"

  lifecycle_policy {
    transition_to_ia = "AFTER_30_DAYS"
  }

  tags = {
    Name = "example-efs"
  }
}

# Create an AWS Backup Plan for the EFS File System
resource "aws_backup_plan" "example" {
  name = "example-backup-plan"

  rule {
    rule_name         = "daily-backup-rule"
    target_vault_name = aws_backup_vault.example.name
    schedule          = "cron(0 12 * * ? *)" # Daily at 12:00 UTC

    lifecycle {
      delete_after = 30 # Retain backups for 30 days
    }

    recovery_point_tags = {
      Environment = "Production"
    }
  }

  advanced_backup_setting {
    resource_type = "EFS"
    backup_options = {
      BackupEnabled = "true"
    }
  }

  tags = {
    Name = "example-backup-plan"
  }
}

# Create an AWS Backup Selection to associate the EFS with the Backup Plan
resource "aws_backup_selection" "example" {
  iam_role_arn = aws_iam_role.backup_role.arn
  name         = "example-backup-selection"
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

# IAM Policy for AWS Backup Role
resource "aws_iam_policy" "backup_policy" {
  name        = "backup-policy"
  description = "Policy to allow AWS Backup to access resources"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "elasticfilesystem:DescribeFileSystems",
          "elasticfilesystem:BackupFileSystem",
          "elasticfilesystem:RestoreFileSystem"
        ]
        Effect   = "Allow"
        Resource = "*"
      },
      {
        Action = [
          "backup:StartBackupJob",
          "backup:ListBackupJobs",
          "backup:ListRecoveryPointsByBackupVault",
          "backup:StartRestoreJob"
        ]
        Effect   = "Allow"
        Resource = "*"
      }
    ]
  })
}

# Attach the IAM Policy to the Role
resource "aws_iam_role_policy_attachment" "backup_policy_attachment" {
  role       = aws_iam_role.backup_role.name
  policy_arn = aws_iam_policy.backup_policy.arn
}