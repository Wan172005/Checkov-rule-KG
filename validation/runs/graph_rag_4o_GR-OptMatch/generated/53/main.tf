provider "aws" {
  region = "us-west-2"
}

# IAM Role for Lex Bot
resource "aws_iam_role" "lex_bot_role" {
  name = "lex-bot-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Sid    = ""
        Principal = {
          Service = "lex.amazonaws.com"
        }
      },
    ]
  })

  tags = {
    created_by = "terraform"
  }
}

# Amazon Lex Bot (V1)
resource "aws_lex_bot" "example_lex_bot" {
  name             = "ExampleLexBot"
  child_directed   = false
  locale           = "en-US"
  process_behavior = "BUILD"

  abort_statement {
    message {
      content      = "Sorry, I am not able to assist at this time."
      content_type = "PlainText"
    }
  }

  clarification_prompt {
    max_attempts = 2

    message {
      content      = "I didn't understand you, what would you like to do?"
      content_type = "PlainText"
    }
  }

  intent {
    intent_name    = "ExampleIntent"
    intent_version = "1"
  }

  idle_session_ttl_in_seconds = 300
  voice_id                    = "Salli"
}

# Amazon Connect Instance
resource "aws_connect_instance" "example_connect_instance" {
  identity_management_type = "CONNECT_MANAGED"
  instance_alias           = "ExampleConnectInstance"

  tags = {
    Environment = "Test"
  }
}

# Amazon Connect Bot Association
resource "aws_connect_bot_association" "example_bot_association" {
  instance_id = aws_connect_instance.example_connect_instance.id

  lex_bot {
    name       = aws_lex_bot.example_lex_bot.name
    lex_region = "us-west-2"
  }
}