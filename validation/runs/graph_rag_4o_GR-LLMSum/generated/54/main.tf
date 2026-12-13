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

# Amazon Lex Bot
resource "aws_lexv2models_bot" "kids_bot" {
  name        = "KidsBot"
  description = "A bot designed for kids with child-directed privacy settings."
  idle_session_ttl_in_seconds = 300
  role_arn                    = aws_iam_role.lex_bot_role.arn
  type                        = "Bot"

  data_privacy {
    child_directed = true
  }

  tags = {
    environment = "production"
    purpose     = "kids_interaction"
  }
}

# Amazon Connect Instance
resource "aws_connect_instance" "connect_instance" {
  identity_management_type = "SAML" # Example configuration; adjust as needed
  instance_alias           = "KidsConnectInstance"

  tags = {
    environment = "production"
    purpose     = "kids_interaction"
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