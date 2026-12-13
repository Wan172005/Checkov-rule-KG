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
  ami           = "ami-0c02fb55956c7d316" # Amazon Linux 2023 x86-64 AMI
  instance_type = "t2.micro"
  key_name      = aws_key_pair.example.key_name

  tags = {
    Name = "example-ec2-instance"
  }
}

# Backup Vault
resource "aws_backup_vault" "example" {
  name = "example-backup-vault"
}

# Backup Plan
resource "aws_backup_plan" "example" {
  name = "example-backup-plan"

  rule {
    rule_name         = "daily-backup-rule"
    target_vault_name = aws_backup_vault.example.name
    schedule          = "cron(0 0 * * ? *)" # Every day at midnight

    lifecycle {
      delete_after = 7
    }
  }

  advanced_backup_setting {
    backup_options = {
      WindowsVSS = "enabled"
    }
    resource_type = "EC2"
  }
}

# IAM Role for Backup Selection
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
  name               = "backup-role"
  assume_role_policy = data.aws_iam_policy_document.assume_role.json
}

resource "aws_iam_role_policy_attachment" "backup_policy_attachment" {
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSBackupServiceRolePolicyForBackup"
  role       = aws_iam_role.backup_role.name
}

# Backup Selection
resource "aws_backup_selection" "example" {
  name          = "example-backup-selection"
  plan_id       = aws_backup_plan.example.id
  iam_role_arn  = aws_iam_role.backup_role.arn
  resources     = [aws_instance.example.arn]
}