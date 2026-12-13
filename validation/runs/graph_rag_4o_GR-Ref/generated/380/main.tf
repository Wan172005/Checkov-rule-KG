provider "aws" {
  region = "us-east-1"
}

# Create an IAM Role for AWS Backup and DLM
data "aws_iam_policy_document" "backup_assume_role_policy" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["backup.amazonaws.com", "dlm.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "backup_role" {
  name               = "backup_role"
  assume_role_policy = data.aws_iam_policy_document.backup_assume_role_policy.json
}

# Create an EFS File System with Lifecycle Policy
resource "aws_efs_file_system" "long_term_storage" {
  creation_token = "long-term-storage"
  encrypted      = true
  performance_mode = "generalPurpose"
  throughput_mode  = "bursting"

  lifecycle_policy {
    transition_to_ia = "AFTER_30_DAYS" # Transition to Infrequent Access after 30 days
    transition_to_archive = "AFTER_90_DAYS" # Transition to Archive after 90 days
  }

  tags = {
    Name = "LongTermStorage"
  }
}

# Create a Backup Vault
resource "aws_backup_vault" "long_term_backup_vault" {
  name = "long-term-backup-vault"

  tags = {
    Name = "LongTermBackupVault"
  }
}

# Create a Backup Plan
resource "aws_backup_plan" "long_term_backup_plan" {
  name = "long-term-backup-plan"

  rule {
    rule_name         = "daily-backup-rule"
    target_vault_name = aws_backup_vault.long_term_backup_vault.name
    schedule          = "cron(0 12 * * ? *)" # Daily backups at 12:00 UTC

    lifecycle {
      cold_storage_after = 30   # Move to cold storage after 30 days
      delete_after       = 365  # Delete backups after 1 year
    }
  }

  advanced_backup_setting {
    backup_options = {
      WindowsVSS = "enabled"
    }
    resource_type = "EFS"
  }

  tags = {
    Name = "LongTermBackupPlan"
  }
}

# Create a DLM Lifecycle Policy for Snapshots
resource "aws_dlm_lifecycle_policy" "snapshot_policy" {
  description        = "Snapshot lifecycle policy for long-term backups"
  execution_role_arn = aws_iam_role.backup_role.arn
  state              = "ENABLED"

  policy_details {
    resource_types = ["VOLUME"]

    schedule {
      name = "daily-snapshot-schedule"

      create_rule {
        interval      = 24
        interval_unit = "HOURS"
        times         = ["00:00"]
      }

      retain_rule {
        count = 30 # Retain snapshots for 30 days
      }

      tags_to_add = {
        SnapshotCreator = "DLM"
      }

      copy_tags = true
    }

    target_tags = {
      Backup = "true"
    }
  }
}