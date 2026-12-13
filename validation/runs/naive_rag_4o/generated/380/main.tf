provider "aws" {
  region = "us-east-1"
}

# S3 Bucket for Long-Term Data Storage
resource "aws_s3_bucket" "long_term_storage" {
  bucket = "long-term-data-storage-bucket"

  lifecycle_rule {
    id      = "transition-to-glacier"
    enabled = true

    transition {
      days          = 30
      storage_class = "GLACIER"
    }

    expiration {
      days = 3650
    }
  }

  tags = {
    Name        = "LongTermDataStorage"
    Environment = "Production"
  }
}

# Backup Vault
resource "aws_backup_vault" "backup_vault" {
  name        = "long-term-backup-vault"
  kms_key_arn = null

  tags = {
    Name        = "LongTermBackupVault"
    Environment = "Production"
  }
}

# IAM Role for AWS Backup
resource "aws_iam_role" "backup_role" {
  name = "aws-backup-role"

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

resource "aws_iam_role_policy_attachment" "backup_policy_attachment" {
  role       = aws_iam_role.backup_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSBackupServiceRolePolicyForBackup"
}

# Backup Plan
resource "aws_backup_plan" "backup_plan" {
  name = "long-term-backup-plan"

  rule {
    rule_name         = "daily-backup-rule"
    target_vault_name = aws_backup_vault.backup_vault.name
    schedule          = "cron(0 12 * * ? *)" # Daily at 12:00 UTC

    lifecycle {
      cold_storage_after = 90
      delete_after       = 180
    }

    recovery_point_tags = {
      Environment = "Production"
    }
  }

  advanced_backup_setting {
    resource_type  = "EC2"
    backup_options = {
      WindowsVSS = "enabled"
    }
  }
}

# Output the S3 Bucket Name and Backup Vault Name
output "s3_bucket_name" {
  value = aws_s3_bucket.long_term_storage.bucket
}

output "backup_vault_name" {
  value = aws_backup_vault.backup_vault.name
}