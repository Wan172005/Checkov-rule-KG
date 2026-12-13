provider "aws" {
  region = "us-east-1"
}

# IAM Role for Kendra Index
resource "aws_iam_role" "kendra_role" {
  name = "kendra-index-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "kendra.amazonaws.com"
        }
      }
    ]
  })

  tags = {
    Environment = "Production"
    Role        = "KendraIndex"
  }
}

# Kendra Index with User Group Resolution Configuration
resource "aws_kendra_index" "example" {
  name     = "example-kendra-index"
  role_arn = aws_iam_role.kendra_role.arn

  user_group_resolution_configuration {
    user_group_resolution_mode = "AWS_SSO"
  }

  tags = {
    Environment = "Production"
    Application = "Kendra"
  }
}