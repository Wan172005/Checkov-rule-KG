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

  tags = {
    created_by = "terraform"
  }
}

# Amazon Lex Bot (V1)
resource "aws_lex_bot" "example_lex_bot" {
  name             = "ExampleLexBot"
  description      = "A sample Lex bot for integration with Amazon Connect"
  child_directed   = false
  process_behavior = "BUILD"
  locale           = "en-US"
  voice_id         = "Salli"

  abort_statement {
    message {
      content      = "Sorry, I am unable to assist at this time."
      content_type = "PlainText"
    }
  }

  clarification_prompt {
    max_attempts = 3

    message {
      content      = "I didn't understand that. Can you please repeat?"
      content_type = "PlainText"
    }
  }

  intent {
    intent_name    = "SampleIntent"
    intent_version = "$LATEST"
  }

  idle_session_ttl_in_seconds = 300
  role_arn                    = aws_iam_role.lex_bot_role.arn
}

# Amazon Connect Bot Association
resource "aws_connect_bot_association" "example_bot_association" {
  instance_id = var.connect_instance_id

  lex_bot {
    name       = aws_lex_bot.example_lex_bot.name
    lex_region = "us-west-2"
  }
}

# Variable for Amazon Connect Instance ID
variable "connect_instance_id" {
  description = "The ID of the Amazon Connect instance"
  type        = string
  default     = "example-connect-instance-id" # Replace with your Connect instance ID
}