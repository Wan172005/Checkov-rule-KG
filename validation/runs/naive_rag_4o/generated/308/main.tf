provider "aws" {
  region = "us-east-1"
}

# Generate a key pair for EC2 instance
resource "aws_key_pair" "ec2_key" {
  key_name   = "ec2-key-pair"
  public_key = "ssh-rsa AAAAB3NzaC1yc2EAAAABIwAAAQEArandompublickeyexample"
}

# Create an EC2 instance
resource "aws_instance" "example" {
  ami           = "ami-0c02fb55956c7d316" # Amazon Linux 2 AMI (replace with a valid AMI ID for your region)
  instance_type = "t2.micro"
  key_name      = aws_key_pair.ec2_key.key_name

  tags = {
    Name = "ExampleEC2Instance"
  }
}

# Create a backup vault
resource "aws_backup_vault" "example_vault" {
  name = "example_backup_vault"

  tags = {
    Environment = "Production"
  }
}

# Create a backup plan
resource "aws_backup_plan" "example_plan" {
  name = "example_backup_plan"

  rule {
    rule_name           = "daily_backup_rule"
    target_vault_name   = aws_backup_vault.example_vault.name
    schedule            = "cron(0 0 * * ? *)" # Daily at midnight UTC
    lifecycle {
      cold_storage_after = 30  # Move to cold storage after 30 days
      delete_after       = 120 # Delete after 120 days
    }
  }

  tags = {
    Environment = "Production"
  }
}

# Associate the EC2 instance with the backup plan
resource "aws_backup_selection" "example_selection" {
  name          = "example_backup_selection"
  iam_role_arn  = aws_iam_role.backup_role.arn
  backup_plan_id = aws_backup_plan.example_plan.id

  resources = [
    aws_instance.example.arn
  ]
}

# IAM Role for AWS Backup
resource "aws_iam_role" "backup_role" {
  name = "backup_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "backup.amazonaws.com"
        }
      }
    ]
  })
}

# IAM Policy Attachment for Backup Role
resource "aws_iam_role_policy_attachment" "backup_policy_attachment" {
  role       = aws_iam_role.backup_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSBackupServiceRolePolicyForBackup"
}