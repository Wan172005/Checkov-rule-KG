terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

# IAM Role for AWS Backup
resource "aws_iam_role" "backup_role" {
  name               = "aws_backup_role"
  assume_role_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Service": "backup.amazonaws.com"
      },
      "Action": "sts:AssumeRole"
    }
  ]
}
EOF
}

resource "aws_iam_policy" "backup_policy" {
  name        = "aws_backup_policy"
  description = "Policy for AWS Backup to manage backups"
  policy      = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "ec2:DescribeInstances",
        "ec2:CreateSnapshot",
        "ec2:DeleteSnapshot",
        "ec2:DescribeSnapshots",
        "ec2:DescribeVolumes",
        "ec2:CreateTags",
        "ec2:DeleteTags"
      ],
      "Resource": "*"
    }
  ]
}
EOF
}

resource "aws_iam_role_policy_attachment" "backup_policy_attachment" {
  role       = aws_iam_role.backup_role.name
  policy_arn = aws_iam_policy.backup_policy.arn
}

# EC2 Instance
resource "aws_instance" "example" {
  ami           = "ami-0c02fb55956c7d316" # Amazon Linux 2 AMI
  instance_type = "t2.micro"
  tags = {
    Name = "ExampleInstance"
  }
}

# Backup Vault
resource "aws_backup_vault" "example_vault" {
  name        = "example_backup_vault"
  kms_key_arn = null
  tags = {
    Environment = "Production"
  }
}

# Backup Plan
resource "aws_backup_plan" "example_plan" {
  name = "daily_backup_plan"

  rule {
    rule_name           = "daily_backup_rule"
    target_vault_name   = aws_backup_vault.example_vault.name
    schedule            = "cron(0 0 * * ? *)" # Daily at midnight UTC
    lifecycle {
      cold_storage_after = 30
      delete_after       = 120
    }
  }
}

# Backup Selection
resource "aws_backup_selection" "example_selection" {
  iam_role_arn = aws_iam_role.backup_role.arn
  name         = "example_backup_selection"
  plan_id      = aws_backup_plan.example_plan.id

  resources = [
    aws_instance.example.arn
  ]
}