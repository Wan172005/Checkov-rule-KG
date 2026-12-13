provider "aws" {
  region = "us-west-2"
}

# Amazon Connect Instance with SAML Authentication
resource "aws_connect_instance" "saml_instance" {
  identity_management_type = "SAML"
  inbound_calls_enabled    = true
  outbound_calls_enabled   = true
  instance_alias           = "saml-connect-instance"
}

# Amazon Lex Bot (V1)
resource "aws_lex_bot" "example_bot" {
  name             = "ExampleBot"
  description      = "An example Lex bot for Connect integration"
  child_directed   = false
  locale           = "en-US"
  process_behavior = "BUILD"

  abort_statement {
    message {
      content      = "Sorry, I am not able to assist at this time."
      content_type = "PlainText"
    }
  }

  clarification_prompt {
    max_attempts = 3

    message {
      content      = "I didn't understand that. Can you please repeat?"
      content_type = "PlainText"
    }
  }

  intent {
    intent_name    = "ExampleIntent"
    intent_version = "1"
  }

  idle_session_ttl_in_seconds = 300
}

# Amazon Connect Bot Association
resource "aws_connect_bot_association" "example_association" {
  instance_id = aws_connect_instance.saml_instance.id

  lex_bot {
    name       = aws_lex_bot.example_bot.name
    lex_region = "us-west-2"
  }
}