# Configure the AWS provider
provider "aws" {
  region = "us-east-1"
}

# Create an RDS option group
resource "aws_db_option_group" "option_group_pike" {
  name                     = "option-group-pike"
  option_group_description = "Option group for SQL Server Enterprise Edition"
  engine_name              = "sqlserver-ee"
  major_engine_version     = "11"

  # Example option: Setting the Timezone to UTC
  option {
    option_name = "Timezone"

    option_settings {
      name  = "TIME_ZONE"
      value = "UTC"
    }
  }

  # Example option: SQL Server Backup and Restore
  option {
    option_name = "SQLSERVER_BACKUP_RESTORE"

    option_settings {
      name  = "IAM_ROLE_ARN"
      value = aws_iam_role.rds_backup_restore_role.arn
    }
  }

  # Example option: Transparent Data Encryption (TDE)
  option {
    option_name = "TDE"
  }
}

# Create an IAM role for SQL Server Backup and Restore
resource "aws_iam_role" "rds_backup_restore_role" {
  name = "rds-backup-restore-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "rds.amazonaws.com"
        }
      }
    ]
  })
}

# Attach a policy to the IAM role for backup and restore permissions
resource "aws_iam_role_policy" "rds_backup_restore_policy" {
  name   = "rds-backup-restore-policy"
  role   = aws_iam_role.rds_backup_restore_role.name
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "s3:ListBucket",
          "s3:GetObject",
          "s3:PutObject"
        ]
        Effect   = "Allow"
        Resource = "*"
      }
    ]
  })
}