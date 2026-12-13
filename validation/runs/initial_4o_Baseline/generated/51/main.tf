provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_role" "lex_bot_role" {
  name               = "lexBotRole"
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
      }
    ]
  })
}

resource "aws_lexv2_bot" "example" {
  name          = "ExampleBot"
  description   = "An example Lex V2 bot"
  role_arn     = aws_iam_role.lex_bot_role.arn
  data_privacy {
    child_dir = true
  }

  idle_session_ttl_in_seconds = 300
  locale                        = "en_US"
  bot_type                      = "CONVERSATIONAL"
  status                        = "READY"
}