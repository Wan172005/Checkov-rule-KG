provider "aws" {
  region = "us-east-1"
}

# Create a KMS key for EFS encryption
resource "aws_kms_key" "efs_key" {
  description = "KMS key for EFS encryption"
}

# Create an EFS file system with lifecycle policy
resource "aws_efs_file_system" "long_term_storage" {
  creation_token = "long-term-storage"
  encrypted      = true
  kms_key_id     = aws_kms_key.efs_key.arn
  performance_mode = "general_purpose"

  lifecycle_policy {
    transition_to_ia = "AFTER_30_DAYS"
  }

  tags = {
    Name        = "LongTermStorage"
    Environment = "Production"
  }
}

# Create a backup vault
resource "aws_backup_vault" "efs_backup_vault" {
  name = "efs-backup-vault"

  tags = {
    Name        = "EFSBackupVault"
    Environment = "Production"
  }
}

# Create a backup plan for the EFS file system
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
    Name        = "EFSBackupPlan"
    Environment = "Production"
  }
}

# Assign the EFS file system to the backup plan
resource "aws_backup_selection" "efs_backup_selection" {
  iam_role_arn = aws_iam_role.backup_role.arn
  name         = "efs-backup-selection"
  plan_id      = aws_backup_plan.efs_backup_plan.id

  resources = [
    aws_efs_file_system.long_term_storage.arn
  ]
}

# IAM role for AWS Backup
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

# Attach the AWS Backup managed policy to the IAM role
resource "aws_iam_role_policy_attachment" "backup_role_policy" {
  role       = aws_iam_role.backup_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSBackupServiceRolePolicyForBackup"
}