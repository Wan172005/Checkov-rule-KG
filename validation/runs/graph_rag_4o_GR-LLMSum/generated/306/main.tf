provider "aws" {
  region = "us-east-1"
}

# IAM Role for AWS Backup
resource "aws_iam_role" "backup_role" {
  name = "aws_backup_role"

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

resource "aws_iam_role_policy" "backup_policy" {
  name   = "aws_backup_policy"
  role   = aws_iam_role.backup_role.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = [
          "ec2:DescribeInstances",
          "ec2:CreateSnapshot",
          "ec2:DeleteSnapshot",
          "ec2:DescribeVolumes",
          "ec2:AttachVolume",
          "ec2:DetachVolume"
        ]
        Resource = "*"
      },
      {
        Effect   = "Allow"
        Action   = [
          "s3:GetBucketAcl",
          "s3:PutObject",
          "s3:GetObject",
          "s3:DeleteObject"
        ]
        Resource = "*"
      }
    ]
  })
}

# Launch Template for EC2 Instance
resource "aws_launch_template" "ec2_template" {
  name          = "ec2-launch-template"
  image_id      = "ami-0c55b159cbfafe1f0" # Replace with a valid AMI ID for your region
  instance_type = "t2.micro"

  tag_specifications {
    resource_type = "instance"
    tags = {
      Name = "BackupInstance"
    }
  }
}

# Backup Vault
resource "aws_backup_vault" "backup_vault" {
  name = "daily-backup-vault"
}

# Backup Plan
resource "aws_backup_plan" "backup_plan" {
  name = "daily-backup-plan"

  rule {
    rule_name         = "daily-backup-rule"
    target_vault_name = aws_backup_vault.backup_vault.name
    schedule          = "cron(0 0 * * ? *)" # Daily at midnight

    lifecycle {
      delete_after = 30 # Retain backups for 30 days
    }
  }
}

# Backup Selection
resource "aws_backup_selection" "backup_selection" {
  name          = "ec2-backup-selection"
  iam_role_arn  = aws_iam_role.backup_role.arn
  backup_plan_id = aws_backup_plan.backup_plan.id

  resources = [
    aws_launch_template.ec2_template.id
  ]
}