provider "aws" {
  region = "us-west-2"
}

# IAM Role for Amazon Lex
resource "aws_iam_role" "lex_role" {
  name = "lex_role_for_kids"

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

# Amazon Lex (V1) Bot
resource "aws_lex_bot" "kids_bot" {
  name             = "KidsBot"
  description      = "A bot designed for kids"
  child_directed   = true
  locale           = "en-US"
  process_behavior = "BUILD"

  abort_statement {
    message {
      content      = "Sorry, I am not able to assist at this time."
      content_type = "PlainText"
    }
  }

  clarification_prompt {
    max_attempts = 3

    message {
      content      = "I didn't understand you. Can you please repeat?"
      content_type = "PlainText"
    }
  }

  intent {
    intent_name    = "PlayGames"
    intent_version = "1"
  }

  idle_session_ttl_in_seconds = 300
  voice_id                    = "Joanna"
}

# Amazon Connect Bot Association
resource "aws_connect_bot_association" "kids_bot_association" {
  instance_id = "your-connect-instance-id" # Replace with your Amazon Connect instance ID

  lex_bot {
    name       = aws_lex_bot.kids_bot.name
    lex_region = "us-west-2"
  }
}