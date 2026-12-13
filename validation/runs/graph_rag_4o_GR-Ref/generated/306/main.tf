provider "aws" {
  region = "us-east-1"
}

# IAM Role for AWS Backup
data "aws_iam_policy_document" "backup_assume_role_policy" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["backup.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "backup_role" {
  name               = "backup_role"
  assume_role_policy = data.aws_iam_policy_document.backup_assume_role_policy.json
}

# Backup Vault
resource "aws_backup_vault" "example_vault" {
  name = "example_backup_vault"
}

# Backup Plan
resource "aws_backup_plan" "daily_backup_plan" {
  name = "daily_backup_plan"

  rule {
    rule_name         = "daily_backup_rule"
    target_vault_name = aws_backup_vault.example_vault.name
    schedule          = "cron(0 0 * * ? *)" # Daily at midnight

    lifecycle {
      delete_after = 30 # Retain backups for 30 days
    }
  }
}

# Backup Selection
resource "aws_backup_selection" "ec2_backup_selection" {
  iam_role_arn = aws_iam_role.backup_role.arn
  name         = "ec2_backup_selection"
  plan_id      = aws_backup_plan.daily_backup_plan.id

  resources = [
    aws_launch_template.ec2_template.id
  ]
}

# Launch Template for EC2 Instance
resource "aws_launch_template" "ec2_template" {
  name          = "ec2_launch_template"
  image_id      = "ami-0c55b159cbfafe1f0" # Replace with a valid AMI ID
  instance_type = "t2.micro"

  tag_specifications {
    resource_type = "instance"

    tags = {
      Name = "BackupInstance"
    }
  }
}