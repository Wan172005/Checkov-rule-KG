provider "aws" {
  region = "us-west-2"
}

resource "aws_key_pair" "my_key" {
  key_name   = "my-key-pair"
  public_key = "ssh-rsa YOUR_PUBLIC_SSH_KEY"
}

resource "aws_instance" "my_instance" {
  ami           = "ami-0c55b159cbfafe1f0" # Example AMI, update as necessary
  instance_type = "t2.micro"
  key_name      = aws_key_pair.my_key.key_name

  tags = {
    Name = "MyInstance"
  }
}

resource "aws_backup_vault" "my_backup_vault" {
  name        = "my-backup-vault"
  encrypted   = true
  iam_role_arn = aws_iam_role.backup_role.arn
}

resource "aws_iam_role" "backup_role" {
  name               = "backup-role"
  assume_role_policy = data.aws_iam_policy_document.backup_assume_role_policy.json
}

data "aws_iam_policy_document" "backup_assume_role_policy" {
  statement {
    actions = ["sts:AssumeRole"]
    
    principals {
      type        = "Service"
      identifiers = ["backup.amazonaws.com"]
    }
  }
}

resource "aws_iam_role_policy" "backup_policy" {
  name   = "backup-policy"
  role   = aws_iam_role.backup_role.id
  policy = data.aws_iam_policy_document.backup_policy.json
}

data "aws_iam_policy_document" "backup_policy" {
  statement {
    actions = [
      "backup:StartBackupJob",
      "backup:CreateBackupPlan",
      "backup:DeleteBackupPlan",
      "backup:TagResource",
      "backup:ListBackupPlans",
      "backup:ListBackupJobs",
      "backup:ListRecoveryPointsByBackupVault"
    ]
    resources = ["*"]
  }
}

resource "aws_backup_plan" "my_backup_plan" {
  name = "my-backup-plan"

  rule {
    rule_name         = "daily-backup"
    target_backup_vault = aws_backup_vault.my_backup_vault.name
    schedule          = "cron(0 0 * * ? *)" // Every day at midnight UTC
    lifecycle {
      delete_after = 30 // Days to retain backups
    }
  }
}

resource "aws_backup_selection" "my_backup_selection" {
  name       = "my-backup-selection"
  backup_plan_id = aws_backup_plan.my_backup_plan.id
  iam_role_arn = aws_iam_role.backup_role.arn

  resources = [aws_instance.my_instance.arn]
}