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

# EC2 Key Pair
resource "aws_key_pair" "example" {
  key_name   = "example-key-pair"
  public_key = file("./key.pub")
}

# EC2 Instance
resource "aws_instance" "example" {
  ami           = "ami-0c02fb55956c7d316" # Amazon Linux 2023 x86-64
  instance_type = "t2.micro"
  key_name      = aws_key_pair.example.key_name

  tags = {
    Name = "example-instance"
  }
}

# Backup Vault
resource "aws_backup_vault" "example" {
  name = "example-backup-vault"

  tags = {
    Name = "example-backup-vault"
  }
}

# Backup Plan
resource "aws_backup_plan" "example" {
  name = "example-backup-plan"

  rule {
    rule_name          = "daily-backup-rule"
    target_vault_name  = aws_backup_vault.example.name
    schedule           = "cron(0 0 * * ? *)" # Every day at midnight
    lifecycle {
      delete_after = 7
    }
  }

  advanced_backup_setting {
    resource_type = "EC2"
  }

  tags = {
    Name = "example-backup-plan"
  }
}

# IAM Role for Backup Selection
resource "aws_iam_role" "backup_role" {
  name = "example-backup-role"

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

resource "aws_iam_policy_attachment" "backup_policy_attachment" {
  name       = "example-backup-policy-attachment"
  roles      = [aws_iam_role.backup_role.name]
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSBackupServiceRolePolicyForBackup"
}

# Backup Selection
resource "aws_backup_selection" "example" {
  iam_role_arn = aws_iam_role.backup_role.arn
  plan_id      = aws_backup_plan.example.id
  name         = "example-backup-selection"

  resources = [
    aws_instance.example.arn
  ]
}