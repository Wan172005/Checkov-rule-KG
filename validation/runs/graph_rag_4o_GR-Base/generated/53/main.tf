provider "aws" {
  region = "us-west-2"
}

# Create an IAM role for the Lex bot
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
          Service = "lex.amazonaws.com"
        }
      },
    ]
  })
}

# Create an Amazon Lex (V1) bot
resource "aws_lex_bot" "example_lex_bot" {
  name             = "ExampleLexBot"
  child_directed   = false
  locale           = "en-US"
  process_behavior = "BUILD"

  abort_statement {
    message {
      content      = "Sorry, I am unable to assist at this time."
      content_type = "PlainText"
    }
  }

  intent {
    intent_name    = "ExampleIntent"
    intent_version = "1"
  }

  idle_session_ttl_in_seconds = 300
  description                 = "Example Lex bot for integration with Amazon Connect"
}

# Create an Amazon Connect instance
resource "aws_connect_instance" "example_connect_instance" {
  identity_management_type = "CONNECT_MANAGED"
  instance_alias           = "ExampleConnectInstance"
}

# Associate the Amazon Connect instance with the Amazon Lex bot
resource "aws_connect_bot_association" "example_bot_association" {
  instance_id = aws_connect_instance.example_connect_instance.id

  lex_bot {
    lex_region = "us-west-2"
    name       = aws_lex_bot.example_lex_bot.name
  }
}