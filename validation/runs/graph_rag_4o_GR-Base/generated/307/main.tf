provider "aws" {
  region = "us-east-1"
}

# Create an EC2 instance
resource "aws_instance" "example" {
  ami           = "ami-0c02fb55956c7d316" # Amazon Linux 2 AMI (replace with a valid AMI ID for your region)
  instance_type = "t2.micro"
  tags = {
    Name = "example-ec2-instance"
  }
}

# Create a backup vault
resource "aws_backup_vault" "example" {
  name = "example-backup-vault"
  tags = {
    Name = "example-backup-vault"
  }
}

# Create a backup plan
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

# Create an IAM role for AWS Backup
data "aws_iam_policy_document" "backup_assume_role" {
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
  name               = "backup-role"
  assume_role_policy = data.aws_iam_policy_document.backup_assume_role.json
}

resource "aws_iam_role_policy_attachment" "backup_policy_attachment" {
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSBackupServiceRolePolicyForBackup"
  role       = aws_iam_role.backup_role.name
}

# Select the EC2 instance for backup
resource "aws_backup_selection" "example" {
  name          = "example-backup-selection"
  plan_id       = aws_backup_plan.example.id
  iam_role_arn  = aws_iam_role.backup_role.arn
  resources     = [aws_instance.example.arn]
}