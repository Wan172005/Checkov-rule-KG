provider "aws" {
  region = "us-east-1"
}

# Create an EC2 Key Pair
resource "aws_key_pair" "example" {
  key_name   = "example-key-pair"
  public_key = file("./key.pub")
}

# Create an EC2 Instance
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["amzn2-ami-kernel-5.10-hvm-2.0.2023*"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }
}

resource "aws_instance" "example" {
  ami           = data.aws_ami.amazon_linux.id
  instance_type = "t2.micro"
  key_name      = aws_key_pair.example.key_name

  tags = {
    Name = "example-instance"
  }
}

# Create a KMS Key for Backup Vault Encryption
resource "aws_kms_key" "backup_key" {
  description         = "KMS key for backup vault encryption"
  enable_key_rotation = true
}

# Create a Backup Vault
resource "aws_backup_vault" "example" {
  name        = "example-backup-vault"
  kms_key_arn = aws_kms_key.backup_key.arn
}

# Create an IAM Role for Backup Selection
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
  name               = "example-backup-role"
  assume_role_policy = data.aws_iam_policy_document.assume_role.json
}

resource "aws_iam_role_policy_attachment" "backup_policy_attachment" {
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSBackupServiceRolePolicyForBackup"
  role       = aws_iam_role.backup_role.name
}

# Create a Backup Plan
resource "aws_backup_plan" "example" {
  name = "example-backup-plan"

  rule {
    rule_name         = "daily-backup-rule"
    target_vault_name = aws_backup_vault.example.name
    schedule          = "cron(0 0 * * ? *)"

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

# Create a Backup Selection
resource "aws_backup_selection" "example" {
  name          = "example-backup-selection"
  plan_id       = aws_backup_plan.example.id
  iam_role_arn  = aws_iam_role.backup_role.arn
  resources     = [aws_instance.example.arn]
}