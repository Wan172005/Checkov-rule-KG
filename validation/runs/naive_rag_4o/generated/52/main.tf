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
        Sid    = ""
        Principal = {
          Service = "lexv2.amazonaws.com"
        }
      },
    ]
  })

  tags = {
    created_by = "terraform"
  }
}

resource "aws_lexv2models_bot" "children_bot" {
  name        = "children_bot"
  description = "A Lex V2 bot designed for children under age 13"
  
  data_privacy {
    child_directed = true
  }

  idle_session_ttl_in_seconds = 300
  role_arn                    = aws_iam_role.lex_bot_role.arn
  type                        = "Bot"

  tags = {
    environment = "production"
    purpose     = "children_bot"
  }
}