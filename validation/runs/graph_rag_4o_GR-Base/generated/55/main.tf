provider "aws" {
  region = "us-west-2"
}

# Create an IAM role for Amazon Connect with SAML authentication
resource "aws_iam_role" "connect_saml_role" {
  name = "connect_saml_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "connect.amazonaws.com"
        }
      },
    ]
  })
}

# Attach a policy to the IAM role for Amazon Connect
resource "aws_iam_policy" "connect_saml_policy" {
  name        = "connect_saml_policy"
  description = "Policy for Amazon Connect SAML authentication"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "connect:StartChatContact",
          "connect:StartOutboundVoiceContact",
          "connect:StopContact",
          "connect:UpdateContactAttributes"
        ]
        Effect   = "Allow"
        Resource = "*"
      },
    ]
  })
}

resource "aws_iam_role_policy_attachment" "connect_saml_policy_attachment" {
  role       = aws_iam_role.connect_saml_role.name
  policy_arn = aws_iam_policy.connect_saml_policy.arn
}

# Create an Amazon Connect instance with SAML authentication
resource "aws_connect_instance" "example" {
  identity_management_type = "SAML"
  instance_alias           = "example-connect-instance"
}

# Create an Amazon Lex (V1) bot
resource "aws_lex_bot" "example_lex_bot" {
  name             = "example_lex_bot"
  child_directed   = false
  locale           = "en-US"
  process_behavior = "BUILD"

  abort_statement {
    message {
      content      = "Sorry, I am not able to assist at this time."
      content_type = "PlainText"
    }
  }

  intent {
    intent_name    = "ExampleIntent"
    intent_version = "1"
  }
}

# Associate the Amazon Lex bot with the Amazon Connect instance
resource "aws_connect_bot_association" "example_bot_association" {
  instance_id = aws_connect_instance.example.id

  lex_bot {
    lex_region = "us-west-2"
    name       = aws_lex_bot.example_lex_bot.name
  }
}