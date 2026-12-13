# Provider Configuration
provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

# IAM Role for Lex V2 Bot
resource "aws_iam_role" "lexv2_bot_role" {
  name = "lexv2_bot_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Sid    = ""
        Principal = {
          Service = "lexv2.amazonaws.com"
        }
      },
    ]
  })

  tags = {
    created_by = "terraform"
  }
}

# AWS Lex V2 Bot
resource "aws_lexv2models_bot" "example_bot" {
  name                        = "example_bot"
  description                 = "An example Lex V2 bot created using Terraform"
  idle_session_ttl_in_seconds = 300 # 5 minutes
  role_arn                    = aws_iam_role.lexv2_bot_role.arn
  type                        = "Bot"

  # Data Privacy Configuration
  data_privacy {
    child_directed = false
  }

  # Tags for the bot
  tags = {
    environment = "development"
    project     = "lexv2_example"
  }
}