provider "aws" {
  region = "us-west-2"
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

data "aws_iam_policy_document" "backup_policy" {
  statement {
    effect = "Allow"

    actions = [
      "ec2:DescribeInstances",
      "ec2:DescribeVolumes",
      "ec2:CreateSnapshot",
      "ec2:DeleteSnapshot",
      "ec2:DescribeSnapshots",
      "ec2:CreateTags",
    ]

    resources = ["*"]
  }
}

resource "aws_iam_role_policy" "backup_policy" {
  name   = "backup-policy"
  role   = aws_iam_role.backup_role.id
  policy = data.aws_iam_policy_document.backup_policy.json
}

# Create a Backup Vault
resource "aws_backup_vault" "example_vault" {
  name = "example-backup-vault"
}

# Create a Backup Plan
resource "aws_backup_plan" "example_plan" {
  name = "daily-backup-plan"

  rule {
    rule_name         = "daily-backup-rule"
    target_vault_name = aws_backup_vault.example_vault.name
    schedule          = "cron(0 0 * * ? *)" # Daily at midnight

    lifecycle {
      delete_after = 30 # Retain backups for 30 days
    }
  }
}

# Create a Launch Template for EC2 instance
resource "aws_launch_template" "example_template" {
  name        = "example-launch-template"
  image_id    = "ami-0c02fb55956c7d316" # Amazon Linux 2 AMI
  instance_type = "t2.micro"
  key_name    = "example-key" # Replace with your key pair name

  network_interfaces {
    associate_public_ip_address = true
  }

  tag_specifications {
    resource_type = "instance"

    tags = {
      Backup = "true" # Tag used for backup selection
    }
  }
}

# Create an EC2 instance using the Launch Template
resource "aws_instance" "example_instance" {
  ami           = aws_launch_template.example_template.image_id
  instance_type = aws_launch_template.example_template.instance_type
  key_name      = aws_launch_template.example_template.key_name

  tags = {
    Backup = "true" # Tag used for backup selection
  }
}

# Backup Selection to include the EC2 instance
resource "aws_backup_selection" "example_selection" {
  iam_role_arn = aws_iam_role.backup_role.arn
  plan_id      = aws_backup_plan.example_plan.id
  name         = "ec2-backup-selection"

  resources = [
    aws_instance.example_instance.arn
  ]
}