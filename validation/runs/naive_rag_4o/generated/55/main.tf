provider "aws" {
  region = "us-west-2"
}

# Create an IAM role for Amazon Connect with SAML authentication
resource "aws_iam_role" "connect_saml_role" {
  name = "connect_saml_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Effect = "Allow",
        Principal = {
          Service = "connect.amazonaws.com"
        },
        Action = "sts:AssumeRole"
      }
    ]
  })
}

# Attach a policy to the IAM role for Amazon Connect
resource "aws_iam_policy" "connect_saml_policy" {
  name        = "connect_saml_policy"
  description = "Policy for Amazon Connect SAML authentication"

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Effect = "Allow",
        Action = [
          "connect:StartChatContact",
          "connect:StartOutboundVoiceContact",
          "connect:StopContact",
          "connect:UpdateContactAttributes",
          "connect:CreateUser",
          "connect:DeleteUser",
          "connect:DescribeUser",
          "connect:ListUsers"
        ],
        Resource = "*"
      }
    ]
  })
}

# Attach the policy to the IAM role
resource "aws_iam_role_policy_attachment" "connect_saml_policy_attachment" {
  role       = aws_iam_role.connect_saml_role.name
  policy_arn = aws_iam_policy.connect_saml_policy.arn
}

# Create an Amazon Connect instance with SAML authentication
resource "aws_connect_instance" "saml_instance" {
  identity_management_type = "SAML"
  instance_alias           = "saml-connect-instance"
}

# Create an Amazon Lex intent
resource "aws_lex_intent" "example_intent" {
  create_version = true
  name           = "example_intent"
  fulfillment_activity {
    type = "ReturnIntent"
  }
  sample_utterances = [
    "I need help with my account.",
    "Can you assist me with my order?"
  ]
}

# Create an Amazon Lex bot
resource "aws_lex_bot" "example_bot" {
  abort_statement {
    message {
      content      = "Sorry, I am unable to assist at this time."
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
    intent_name    = aws_lex_intent.example_intent.name
    intent_version = "1"
  }

  child_directed   = false
  name             = "example_lex_bot"
  process_behavior = "BUILD"
}

# Associate the Amazon Lex bot with the Amazon Connect instance
resource "aws_connect_bot_association" "bot_association" {
  instance_id = aws_connect_instance.saml_instance.id
  lex_bot {
    lex_region = "us-west-2"
    name       = aws_lex_bot.example_bot.name
  }
}