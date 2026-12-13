provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_role" "lexv2_role" {
  name = "lexv2_children_bot_role"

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
    purpose    = "lexv2_children_bot"
  }
}

resource "aws_lexv2models_bot" "children_bot" {
  name        = "ChildrenBot"
  description = "A Lex V2 bot designed for children under age 13"
  
  data_privacy {
    child_directed = true
  }

  idle_session_ttl_in_seconds = 300
  role_arn                    = aws_iam_role.lexv2_role.arn
  type                        = "Bot"

  tags = {
    environment = "production"
    purpose     = "children_bot"
  }
}