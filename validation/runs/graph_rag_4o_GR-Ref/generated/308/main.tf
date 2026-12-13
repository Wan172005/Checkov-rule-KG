provider "aws" {
  region = "us-east-1"
}

# Create a KMS key for encrypting backups
resource "aws_kms_key" "backup_key" {
  description             = "KMS key for encrypting AWS Backup data"
  enable_key_rotation     = true
  deletion_window_in_days = 30
}

# Create a backup vault
resource "aws_backup_vault" "backup_vault" {
  name        = "daily-backup-vault"
  kms_key_arn = aws_kms_key.backup_key.arn
  tags = {
    Environment = "Production"
  }
}

# Create an IAM role for AWS Backup
data "aws_iam_policy_document" "backup_assume_role_policy" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["backup.amazonaws.com"]
    }

    effect = "Allow"
  }
}

resource "aws_iam_role" "backup_role" {
  name               = "aws-backup-role"
  assume_role_policy = data.aws_iam_policy_document.backup_assume_role_policy.json
}

resource "aws_iam_role_policy" "backup_policy" {
  name   = "aws-backup-policy"
  role   = aws_iam_role.backup_role.id
  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Effect   = "Allow",
        Action   = ["ec2:DescribeInstances", "ec2:CreateSnapshot", "ec2:DeleteSnapshot"],
        Resource = "*"
      }
    ]
  })
}

# Create a backup plan
resource "aws_backup_plan" "daily_backup_plan" {
  name = "daily-backup-plan"

  rule {
    rule_name         = "daily-backup-rule"
    target_vault_name = aws_backup_vault.backup_vault.name
    schedule          = "cron(0 0 * * ? *)" # Daily at midnight UTC

    lifecycle {
      delete_after = 30 # Retain backups for 30 days
    }
  }
}

# Create a key pair for the EC2 instance
resource "aws_key_pair" "ec2_key_pair" {
  key_name   = "ec2-key-pair"
  public_key = "ssh-rsa AAAAB3NzaC1yc2EAAAABIwAAAQEAr+...your-public-key..."
}

# Create an EC2 instance
resource "aws_instance" "web_server" {
  ami           = "ami-0c55b159cbfafe1f0" # Amazon Linux 2 AMI
  instance_type = "t2.micro"
  key_name      = aws_key_pair.ec2_key_pair.key_name

  tags = {
    Name = "WebServer"
  }
}

# Add the EC2 instance to the backup plan
resource "aws_backup_selection" "ec2_backup_selection" {
  iam_role_arn = aws_iam_role.backup_role.arn
  name         = "ec2-backup-selection"
  plan_id      = aws_backup_plan.daily_backup_plan.id

  resources = [
    aws_instance.web_server.arn
  ]
}