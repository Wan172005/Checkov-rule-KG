provider "aws" {
  region = "us-east-1"
}

# Generate an EC2 Key Pair
resource "aws_key_pair" "example" {
  key_name   = "example-key-pair"
  public_key = "ssh-rsa AAAAB3NzaC1yc2EAAAABIwAAAQEArz...your-public-key-here"
}

# Create an EC2 Instance
resource "aws_instance" "example" {
  ami           = "ami-0c02fb55956c7d316" # Amazon Linux 2 AMI (replace with your preferred AMI)
  instance_type = "t2.micro"
  key_name      = aws_key_pair.example.key_name

  tags = {
    Name = "example-ec2-instance"
  }
}

# Create a Backup Vault
resource "aws_backup_vault" "example" {
  name = "example_backup_vault"
}

# Create a Backup Plan
resource "aws_backup_plan" "example" {
  name = "example_backup_plan"

  rule {
    rule_name         = "daily_backup_rule"
    target_vault_name = aws_backup_vault.example.name
    schedule          = "cron(0 0 * * ? *)" # Daily at midnight

    lifecycle {
      delete_after = 30 # Retain backups for 30 days
    }
  }
}

# IAM Role for AWS Backup
data "aws_iam_policy_document" "assume_role" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["backup.amazonaws.com"]
    }

    actions = ["sts:AssumeRole"]
  }
}

resource "aws_iam_role" "backup_role" {
  name               = "backup_service_role"
  assume_role_policy = data.aws_iam_policy_document.assume_role.json
}

resource "aws_iam_role_policy_attachment" "backup_policy_attachment" {
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSBackupServiceRolePolicyForBackup"
  role       = aws_iam_role.backup_role.name
}

# Backup Selection for EC2 Instance
resource "aws_backup_selection" "example" {
  name          = "example_backup_selection"
  plan_id       = aws_backup_plan.example.id
  iam_role_arn  = aws_iam_role.backup_role.arn
  resources     = [aws_instance.example.arn]
}