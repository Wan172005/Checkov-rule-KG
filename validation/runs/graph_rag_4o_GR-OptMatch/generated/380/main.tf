provider "aws" {
  region = "us-east-1"
}

# Create an EFS File System with a Lifecycle Policy
resource "aws_efs_file_system" "long_term_storage" {
  creation_token = "long-term-storage"
  encrypted      = true
  performance_mode = "generalPurpose"

  lifecycle_policy {
    transition_to_ia = "AFTER_30_DAYS" # Transition to Infrequent Access after 30 days
  }

  tags = {
    Name = "LongTermStorage"
    Environment = "Production"
  }
}

# Create a Backup Vault for storing backups
resource "aws_backup_vault" "efs_backup_vault" {
  name = "efs-backup-vault"

  tags = {
    Name = "EFSBackupVault"
    Environment = "Production"
  }
}

# Create a Backup Plan for the EFS File System
resource "aws_backup_plan" "efs_backup_plan" {
  name = "efs-backup-plan"

  rule {
    rule_name         = "daily-backup-rule"
    target_vault_name = aws_backup_vault.efs_backup_vault.name
    schedule          = "cron(0 12 * * ? *)" # Daily at 12:00 UTC

    lifecycle {
      delete_after = 90 # Retain backups for 90 days
    }
  }

  tags = {
    Name = "EFSBackupPlan"
    Environment = "Production"
  }
}

# Create a Backup Selection to associate the EFS File System with the Backup Plan
resource "aws_backup_selection" "efs_backup_selection" {
  name          = "efs-backup-selection"
  iam_role_arn  = aws_iam_role.backup_role.arn
  backup_plan_id = aws_backup_plan.efs_backup_plan.id

  resources = [
    aws_efs_file_system.long_term_storage.arn
  ]
}

# IAM Role for AWS Backup Service
resource "aws_iam_role" "backup_role" {
  name = "backup-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "backup.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}

# IAM Policy for the Backup Role
resource "aws_iam_policy" "backup_policy" {
  name        = "backup-policy"
  description = "Policy for AWS Backup Service to access EFS"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "elasticfilesystem:DescribeFileSystems",
          "elasticfilesystem:DescribeMountTargets",
          "elasticfilesystem:DescribeTags",
          "elasticfilesystem:ListTagsForResource",
          "elasticfilesystem:Backup"
        ]
        Resource = "*"
      },
      {
        Effect = "Allow"
        Action = [
          "backup:StartBackupJob",
          "backup:ListBackupJobs",
          "backup:GetBackupVaultAccessPolicy",
          "backup:ListBackupVaults",
          "backup:ListRecoveryPointsByBackupVault",
          "backup:GetRecoveryPointRestoreMetadata",
          "backup:StartRestoreJob"
        ]
        Resource = "*"
      }
    ]
  })
}

# Attach the Policy to the Backup Role
resource "aws_iam_role_policy_attachment" "backup_role_attachment" {
  role       = aws_iam_role.backup_role.name
  policy_arn = aws_iam_policy.backup_policy.arn
}