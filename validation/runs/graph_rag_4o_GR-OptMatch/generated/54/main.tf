provider "aws" {
  region = "us-west-2"
}

# IAM Role for Lex Bot
resource "aws_iam_role" "lex_bot_role" {
  name = "lex_bot_role_for_kids"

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
    purpose = "lex_bot_for_kids"
  }
}

# Amazon Lex V2 Bot
resource "aws_lexv2models_bot" "kids_bot" {
  name                        = "KidsBot"
  description                 = "A bot designed for kids"
  idle_session_ttl_in_seconds = 300
  role_arn                    = aws_iam_role.lex_bot_role.arn
  type                        = "Bot"

  data_privacy {
    child_directed = true
  }

  tags = {
    environment = "production"
    purpose     = "kids_bot"
  }
}

# Amazon Connect Instance
resource "aws_connect_instance" "connect_instance" {
  identity_management_type = "CONNECT_MANAGED"

  instance_alias = "KidsConnectInstance"

  tags = {
    environment = "production"
    purpose     = "connect_instance_for_kids"
  }
}

# Amazon Connect Bot Association
resource "aws_connect_bot_association" "kids_bot_association" {
  instance_id = aws_connect_instance.connect_instance.id

  lex_bot {
    lex_region = "us-west-2"
    name       = aws_lexv2models_bot.kids_bot.name
  }
}