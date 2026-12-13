provider "aws" {
  region = "us-west-2"
}

resource "aws_iam_role" "lex_bot_role" {
  name = "LexBotRoleForKids"
  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Action    = "sts:AssumeRole",
        Effect    = "Allow",
        Principal = {
          Service = "lex.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_lex_bot" "kids_bot" {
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
    intent_name    = "KidsIntent"
    intent_version = "1"
  }

  child_directed   = true
  name             = "KidsLexBot"
  process_behavior = "BUILD"
  role_arn         = aws_iam_role.lex_bot_role.arn
}

resource "aws_connect_instance" "example" {
  identity_management_type = "CONNECT_MANAGED"
  instance_alias           = "KidsConnectInstance"
}

resource "aws_connect_bot_association" "kids_bot_association" {
  instance_id = aws_connect_instance.example.id
  lex_bot {
    lex_region = "us-west-2"
    name       = aws_lex_bot.kids_bot.name
  }
}