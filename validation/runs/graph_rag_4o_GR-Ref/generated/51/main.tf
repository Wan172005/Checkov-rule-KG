provider "aws" {
  region = "us-east-1"
}

# IAM Role for Lex V2 Bot
resource "aws_iam_role" "lex_bot_role" {
  name = "lex_bot_role"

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
  description                 = "This is an example Lex V2 bot created using Terraform."
  idle_session_ttl_in_seconds = 300
  role_arn                    = aws_iam_role.lex_bot_role.arn
  type                        = "Bot"

  data_privacy {
    child_directed = false
  }

  tags = {
    environment = "development"
    project     = "lex-bot"
  }
}