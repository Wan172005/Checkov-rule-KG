provider "aws" {
  region = "us-east-1"
}

resource "aws_kms_key" "efs_encryption_key" {
  description             = "KMS key for EFS encryption"
  deletion_window_in_days = 30
  enable_key_rotation     = true
}

resource "aws_efs_file_system" "example" {
  encrypted          = true
  kms_key_id         = aws_kms_key.efs_encryption_key.arn
  performance_mode   = "generalPurpose"
  throughput_mode    = "bursting"
  tags = {
    Name = "example-efs"
  }

  lifecycle_policy {
    transition_to_ia = "AFTER_30_DAYS"
    transition_to_archive = "AFTER_90_DAYS"
  }
}

resource "aws_backup_vault" "example_vault" {
  name        = "example-backup-vault"
  kms_key_arn = aws_kms_key.efs_encryption_key.arn
  tags = {
    Name = "example-backup-vault"
  }
}

resource "aws_backup_plan" "example_plan" {
  name = "example-backup-plan"

  rule {
    rule_name             = "daily-backup"
    target_vault_name     = aws_backup_vault.example_vault.name
    schedule              = "cron(0 12 * * ? *)" # Daily at 12:00 UTC
    lifecycle {
      cold_storage_after = 30
      delete_after       = 120
    }
  }
}

resource "aws_backup_selection" "example_selection" {
  iam_role_arn = aws_iam_role.backup_role.arn
  name         = "efs-backup-selection"
  plan_id      = aws_backup_plan.example_plan.id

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
}

resource "aws_iam_policy" "backup_policy" {
  name        = "backup-policy"
  description = "Policy for AWS Backup to access resources"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "ec2:DescribeVolumes",
          "ec2:DescribeInstances",
          "ec2:DescribeSnapshots",
          "efs:DescribeFileSystems",
          "efs:DescribeMountTargets",
          "efs:DescribeTags",
          "kms:ListKeys",
          "kms:ListAliases",
          "kms:DescribeKey",
          "kms:GenerateDataKeyWithoutPlaintext",
          "kms:Decrypt"
        ]
        Effect   = "Allow"
        Resource = "*"
      },
      {
        Action = [
          "backup:StartBackupJob",
          "backup:ListBackupJobs",
          "backup:ListRecoveryPointsByBackupVault",
          "backup:ListBackupVaults",
          "backup:ListProtectedResources",
          "backup:DescribeBackupVault",
          "backup:DescribeProtectedResource",
          "backup:DescribeRecoveryPoint",
          "backup:DeleteRecoveryPoint"
        ]
        Effect   = "Allow"
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "backup_policy_attachment" {
  role       = aws_iam_role.backup_role.name
  policy_arn = aws_iam_policy.backup_policy.arn
}