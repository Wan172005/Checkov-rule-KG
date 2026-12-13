provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_role" "ec2_backup_role" {
  name = "ec2_backup_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}

resource "aws_iam_role_policy" "ec2_backup_policy" {
  name   = "ec2_backup_policy"
  role   = aws_iam_role.ec2_backup_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "backup:StartBackupJob",
          "backup:ListBackupPlans",
          "backup:ListBackupJobs",
          "backup:ListBackupSelections",
          "backup:ListBackupVaults",
          "backup:CreateBackupVault",
          "backup:DeleteBackupVault",
          "backup:TagResource",
          "backup:UntagResource"
        ]
        Resource = "*"
      }
    ]
  })
}

resource "aws_instance" "my_ec2_instance" {
  ami           = "ami-0c55b159cbfafe1f0"  # Amazon Linux 2 AMI
  instance_type = "t2.micro"

  iam_instance_profile = aws_iam_instance_profile.ec2_backup_instance_profile.name

  tags = {
    Name = "MyEC2Instance"
  }
}

resource "aws_iam_instance_profile" "ec2_backup_instance_profile" {
  name = "ec2_backup_instance_profile"
  role = aws_iam_role.ec2_backup_role.name
}

resource "aws_backup_plan" "daily_backup_plan" {
  name = "daily_backup_plan"

  rule {
    rule_name         = "daily_backup_rule"
    target_vault_name = aws_backup_vault.my_backup_vault.name
    schedule          = "cron(0 0 * * ? *)" # Every day at midnight
    lifecycle {
      delete {
        days = 30
      }
    }
  }
}

resource "aws_backup_vault" "my_backup_vault" {
  name          = "my_backup_vault"
  encryption_key = aws_kms_key.my_kms_key.id
}

resource "aws_kms_key" "my_kms_key" {
  description = "KMS key for encrypting backups"
}

resource "aws_backup_selection" "ec2_backup_selection" {
  name          = "ec2_backup_selection"
  backup_plan_id = aws_backup_plan.daily_backup_plan.id
  iam_role_arn   = aws_iam_role.ec2_backup_role.arn

  resources = [aws_instance.my_ec2_instance.arn]
}