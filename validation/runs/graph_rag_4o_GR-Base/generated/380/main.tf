provider "aws" {
  region = "us-east-1"
}

# Create an EFS File System for long-term data storage
resource "aws_efs_file_system" "long_term_storage" {
  creation_token = "long-term-storage"
  encrypted      = true

  tags = {
    Name = "LongTermStorage"
  }
}

# Create a Backup Vault for storing backups
resource "aws_backup_vault" "long_term_backup_vault" {
  name = "long-term-backup-vault"

  tags = {
    Name = "LongTermBackupVault"
  }
}

# Create a Backup Plan for regular backups
resource "aws_backup_plan" "long_term_backup_plan" {
  name = "long-term-backup-plan"

  rule {
    rule_name         = "daily-backup-rule"
    target_vault_name = aws_backup_vault.long_term_backup_vault.name
    schedule          = "cron(0 12 * * ? *)" # Daily at 12:00 UTC

    lifecycle {
      delete_after = 365 # Retain backups for 1 year
    }
  }

  tags = {
    Name = "LongTermBackupPlan"
  }
}

# Create a Backup Selection to include the EFS in the backup plan
resource "aws_backup_selection" "efs_backup_selection" {
  name          = "efs-backup-selection"
  iam_role_arn  = aws_iam_role.backup_role.arn
  backup_plan_id = aws_backup_plan.long_term_backup_plan.id

  resources = [
    aws_efs_file_system.long_term_storage.arn
  ]
}

# IAM Role for AWS Backup
data "aws_iam_policy_document" "backup_assume_role" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["backup.amazonaws.com"]
    }

    actions = ["sts:AssumeRole"]
  }
}

resource "aws_iam_role" "backup_role" {
  name               = "backup-role"
  assume_role_policy = data.aws_iam_policy_document.backup_assume_role.json
}

data "aws_iam_policy_document" "backup_policy" {
  statement {
    effect = "Allow"

    actions = [
      "ec2:CreateSnapshot",
      "ec2:CreateSnapshots",
      "ec2:DeleteSnapshot",
      "ec2:DescribeInstances",
      "ec2:DescribeVolumes",
      "ec2:DescribeSnapshots",
      "elasticfilesystem:DescribeFileSystems",
      "elasticfilesystem:Backup",
      "elasticfilesystem:Restore"
    ]

    resources = ["*"]
  }
}

resource "aws_iam_role_policy" "backup_policy" {
  name   = "backup-policy"
  role   = aws_iam_role.backup_role.id
  policy = data.aws_iam_policy_document.backup_policy.json
}