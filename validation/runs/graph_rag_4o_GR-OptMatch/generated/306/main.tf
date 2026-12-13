provider "aws" {
  region = "us-east-1"
}

# IAM Role for AWS Backup
resource "aws_iam_role" "backup_role" {
  name = "backup-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Action    = "sts:AssumeRole",
        Effect    = "Allow",
        Principal = {
          Service = "backup.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_policy" "backup_policy" {
  name        = "backup-policy"
  description = "Policy for AWS Backup to access EC2 resources"

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Action   = [
          "ec2:DescribeInstances",
          "ec2:CreateSnapshot",
          "ec2:DeleteSnapshot",
          "ec2:DescribeVolumes",
          "ec2:CreateTags"
        ],
        Effect   = "Allow",
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "backup_policy_attachment" {
  role       = aws_iam_role.backup_role.name
  policy_arn = aws_iam_policy.backup_policy.arn
}

# Launch Template for EC2 Instance
resource "aws_launch_template" "ec2_template" {
  name        = "ec2-launch-template"
  description = "Launch template for EC2 instance"

  image_id      = "ami-0c02fb55956c7d316" # Example Amazon Linux 2 AMI ID
  instance_type = "t2.micro"
  key_name      = "my-key-pair" # Replace with your key pair name

  tag_specifications {
    resource_type = "instance"

    tags = {
      Name = "BackupInstance"
    }
  }
}

# Backup Vault
resource "aws_backup_vault" "backup_vault" {
  name        = "daily-backup-vault"
  kms_key_arn = null # Use default AWS-managed key
}

# Backup Plan
resource "aws_backup_plan" "daily_backup_plan" {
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

# Output the EC2 Launch Template ID
output "launch_template_id" {
  value = aws_launch_template.ec2_template.id
}