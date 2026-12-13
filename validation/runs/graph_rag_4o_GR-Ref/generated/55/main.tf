provider "aws" {
  region = "us-west-2"
}

# IAM Role for Lex Bot
resource "aws_iam_role" "lex_bot_role" {
  name = "lex_bot_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "lex.amazonaws.com"
        }
      },
    ]
  })
}

# Amazon Lex Bot
resource "aws_lex_bot" "example_lex_bot" {
  name             = "ExampleLexBot"
  description      = "Example bot for Amazon Connect integration"
  child_directed   = false
  process_behavior = "BUILD"
  locale           = "en-US"
  voice_id         = "Salli"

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

  idle_session_ttl_in_seconds = 600
}

# Amazon Connect Instance
resource "aws_connect_instance" "example_connect_instance" {
  identity_management_type = "SAML"
  instance_alias           = "example-connect-instance"
}

# Amazon Connect Bot Association
resource "aws_connect_bot_association" "example_bot_association" {
  instance_id = aws_connect_instance.example_connect_instance.id

  lex_bot {
    lex_region = "us-west-2"
    name       = aws_lex_bot.example_lex_bot.name
  }
}