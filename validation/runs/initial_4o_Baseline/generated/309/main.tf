provider "aws" {
  region = "us-east-1"
}

resource "aws_key_pair" "ec2_key" {
  key_name   = "my-key-pair"
  public_key = file("./key.pub")
}

resource "aws_instance" "ec2_instance" {
  ami           = "ami-08f8b0db5321a5ef4" # Amazon Linux 2023 x86-64
  instance_type = "t2.micro"
  key_name      = aws_key_pair.ec2_key.key_name

  tags = {
    Name = "MyEC2Instance"
  }
}

resource "aws_backup_vault" "backup_vault" {
  name = "my_backup_vault"
}

resource "aws_backup_plan" "backup_plan" {
  name = "my_backup_plan"

  rule {
    rule_name         = "daily_backup"
    target_vault_name = aws_backup_vault.backup_vault.name
    schedule          = "cron(0 0 * * ? *)" # Every day at midnight UTC

    lifecycle {
      delete_after = 7
    }

    advanced_backup_setting {
      resource_type = "EC2"
    }
  }
}

resource "aws_backup_selection" "backup_selection" {
  name          = "my_backup_selection"
  backup_plan_id = aws_backup_plan.backup_plan.id
  iam_role_arn  = aws_iam_role.backup_role.arn

  resources = [
    aws_instance.ec2_instance.arn,
  ]
}

resource "aws_iam_role" "backup_role" {
  name = "AWSBackupRole"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Principal = {
          Service = "backup.amazonaws.com"
        }
        Effect    = "Allow"
        Sid       = "
      },
    ]
  })
}

resource "aws_iam_role_policy_attachment" "backup_policy" {
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSBackupServiceRolePolicyForBackup"
  role       = aws_iam_role.backup_role.name
}