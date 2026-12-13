provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_role" "lex_bot_role" {
  name = "lex_bot_role_for_children"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "lexv2.amazonaws.com"
        }
      },
    ]
  })

  tags = {
    created_by = "terraform"
    purpose    = "lex_bot_for_children"
  }
}

resource "aws_lexv2models_bot" "children_bot" {
  name        = "ChildrenBot"
  description = "A bot designed for children under COPPA compliance"
  idle_session_ttl_in_seconds = 300
  role_arn                    = aws_iam_role.lex_bot_role.arn
  type                        = "Bot"

  data_privacy {
    child_directed = true
  }

  tags = {
    environment = "production"
    purpose     = "children_bot"
  }
}