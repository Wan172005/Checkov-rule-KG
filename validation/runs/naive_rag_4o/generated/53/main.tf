provider "aws" {
  region = "us-west-2"
}

# Data source to get the current AWS region
data "aws_region" "current" {}

# Create an Amazon Connect instance
resource "aws_connect_instance" "example" {
  identity_management_type = "SAML"
  instance_alias           = "example-connect-instance"
}

# IAM Role for Lex bot
resource "aws_iam_role" "lex_bot_role" {
  name = "LexBotRole"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Effect    = "Allow"
        Principal = {
          Service = "lex.amazonaws.com"
        }
      }
    ]
  })
}

# Create an Amazon Lex Intent
resource "aws_lex_intent" "example" {
  create_version = true
  name           = "connect_lex_intent"
  fulfillment_activity {
    type = "ReturnIntent"
  }
  sample_utterances = [
    "I would like to pick up flowers.",
  ]
}

# Create an Amazon Lex Bot
resource "aws_lex_bot" "example" {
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
    intent_name    = aws_lex_intent.example.name
    intent_version = "1"
  }

  child_directed   = false
  name             = "connect_lex_bot"
  process_behavior = "BUILD"
  role_arn         = aws_iam_role.lex_bot_role.arn
}

# Associate the Lex bot with the Connect instance
resource "aws_connect_bot_association" "example" {
  instance_id = aws_connect_instance.example.id
  lex_bot {
    lex_region = data.aws_region.current.name
    name       = aws_lex_bot.example.name
  }
}