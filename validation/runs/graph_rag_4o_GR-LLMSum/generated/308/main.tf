provider "aws" {
  region = "us-east-1"
}

# Create an EC2 Key Pair
resource "aws_key_pair" "example" {
  key_name   = "example-key-pair"
  public_key = "ssh-rsa AAAAB3NzaC1yc2EAAAABIwAAAQEA7..."
}

# Create an EC2 Instance
resource "aws_instance" "example" {
  ami           = "ami-0c02fb55956c7d316" # Amazon Linux 2 AMI
  instance_type = "t2.micro"
  key_name      = aws_key_pair.example.key_name

  tags = {
    Name = "example-ec2-instance"
  }
}

# Create an IAM Role for AWS Backup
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

# Attach a Policy to the IAM Role
resource "aws_iam_policy_attachment" "backup_policy_attachment" {
  name       = "backup-policy-attachment"
  roles      = [aws_iam_role.backup_role.name]
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSBackupServiceRolePolicyForBackup"
}

# Create a Backup Vault
resource "aws_backup_vault" "example" {
  name        = "example-backup-vault"
  kms_key_arn = null # Default AWS-managed key
}

# Create a Backup Plan
resource "aws_backup_plan" "example" {
  name = "example-backup-plan"

  rule {
    rule_name         = "daily-backup-rule"
    target_vault_name = aws_backup_vault.example.name
    schedule          = "cron(0 0 * * ? *)" # Daily at midnight

    lifecycle {
      delete_after = 30 # Retain backups for 30 days
    }
  }
}

# Create a Backup Selection
resource "aws_backup_selection" "example" {
  iam_role_arn = aws_iam_role.backup_role.arn
  name         = "example-backup-selection"
  plan_id      = aws_backup_plan.example.id

  resources = [
    aws_instance.example.arn
  ]
}