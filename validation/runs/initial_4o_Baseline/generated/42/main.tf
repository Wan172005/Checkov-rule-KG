provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_role" "lex_bot_role" {
  name = "lex_bot_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Principal = {
          Service = "lex.amazonaws.com"
        }
        Effect    = "Allow"
        Sid       = "
      },
    ]
  })
}

resource "aws_lex_bot" "example" {
  name                = "example-bot"
  description         = "An example Lex bot"
  locale              = "en-US"
  child_directed      = false

  process_behavior    = "BUILD"
  bot_type            = "CONVERSATIONAL"

  clarification_prompt {
    messages {
      content  = "Sorry, I didn't understand that. Can you please repeat?"
      content_type = "PlainText"
    }
    max_attempts = 2
  }

  abort_statement {
    messages {
      content  = "I'm sorry, I can't help with that."
      content_type = "PlainText"
    }
  }

  checksum = "
  depends_on = [aws_iam_role.lex_bot_role]
}