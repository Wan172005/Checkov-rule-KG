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

# IAM Role for EC2 Instance
resource "aws_iam_role" "ec2_role" {
  name               = "ec2_backup_role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Effect    = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })
}

# IAM Policy for EC2 Role
resource "aws_iam_policy" "ec2_backup_policy" {
  name        = "ec2_backup_policy"
  description = "Policy to allow EC2 instance to be backed up"
  policy      = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action   = [
          "ec2:DescribeInstances",
          "ec2:DescribeVolumes",
          "ec2:DescribeTags"
        ]
        Effect   = "Allow"
        Resource = "*"
      }
    ]
  })
}

# Attach Policy to Role
resource "aws_iam_role_policy_attachment" "ec2_backup_policy_attachment" {
  role       = aws_iam_role.ec2_role.name
  policy_arn = aws_iam_policy.ec2_backup_policy.arn
}

# Instance Profile for EC2
resource "aws_iam_instance_profile" "ec2_instance_profile" {
  name = "ec2_instance_profile"
  role = aws_iam_role.ec2_role.name
}

# EC2 Instance
resource "aws_instance" "example" {
  ami           = "ami-0c02fb55956c7d316" # Amazon Linux 2 AMI
  instance_type = "t2.micro"
  iam_instance_profile = aws_iam_instance_profile.ec2_instance_profile.name

  tags = {
    Name = "ExampleEC2Instance"
  }
}

# Backup Vault
resource "aws_backup_vault" "example_vault" {
  name = "example_backup_vault"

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
    schedule            = "cron(0 0 * * ? *)" # Every day at midnight
    lifecycle {
      cold_storage_after = 30   # Move to cold storage after 30 days
      delete_after       = 120  # Delete after 120 days
    }
  }

  tags = {
    Environment = "Production"
  }
}

# Backup Selection
resource "aws_backup_selection" "example_selection" {
  iam_role_arn = aws_iam_role.ec2_role.arn
  plan_id      = aws_backup_plan.example_plan.id
  name         = "ec2_backup_selection"

  resources = [
    aws_instance.example.arn
  ]
}