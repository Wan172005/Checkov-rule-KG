provider "aws" {
  region = "us-west-2"
}

resource "aws_iam_role" "backup_role" {
  name = "backup_role"
  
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

resource "aws_iam_policy" "backup_policy" {
  name        = "backup_policy"
  description = "Policy to allow AWS Backup operations"
  
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action   = [
          "backup:StartBackupJob",
          "backup:DescribeBackupJob",
          "backup:ListBackupJobs",
          "backup:CreateBackupVault",
          "backup:DeleteBackupVault",
          "backup:PutBackupVaultAccessPolicy"
        ]
        Effect   = "Allow"
        Resource = "*"
      },
    ]
  })
}

resource "aws_iam_role_policy_attachment" "attach_backup_policy" {
  policy_arn = aws_iam_policy.backup_policy.arn
  role       = aws_iam_role.backup_role.name
}

resource "aws_instance" "my_ec2_instance" {
  ami           = "ami-0c55b159cbfafe1f0" # Example AMI for Amazon Linux 2
  instance_type = "t2.micro"

  tags = {
    Name = "MyEC2Instance"
  }
}

resource "aws_backup_vault" "backup_vault" {
  name          = "my_backup_vault"
  encryption_key = "alias/aws/backup"
}

resource "aws_backup_plan" "daily_backup_plan" {
  name = "daily_backup_plan"

  rule {
    rule_name         = "daily_backup_rule"
    target_backup_vault = aws_backup_vault.backup_vault.name
    schedule          = "cron(0 0 * * ? *)"  # Midnight UTC daily
    lifecycle {
      delete {
        after = 35  # Days after backup to delete
      }
    }
  }
}

resource "aws_backup_selection" "ec2_backup_selection" {
  backup_plan_id = aws_backup_plan.daily_backup_plan.id
  name           = "ec2_backup_selection"

  resources = [
    aws_instance.my_ec2_instance.arn,
  ]
}