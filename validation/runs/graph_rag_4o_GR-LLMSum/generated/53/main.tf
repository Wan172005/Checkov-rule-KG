provider "aws" {
  region = "us-west-2"
}

# Create an Amazon Connect instance
resource "aws_connect_instance" "example" {
  identity_management_type = "CONNECT_MANAGED"
  instance_alias           = "example-connect-instance"
}

# Create an Amazon Lex (V1) bot
resource "aws_lex_bot" "example" {
  name             = "ExampleBot"
  description      = "A sample Lex V1 bot for Connect integration"
  child_directed   = false
  locale           = "en-US"
  process_behavior = "BUILD"

  abort_statement {
    message {
      content      = "Sorry, I am unable to assist at this time."
      content_type = "PlainText"
    }
  }

  clarification_prompt {
    max_attempts = 2

    message {
      content      = "I didn't understand that. Can you please repeat?"
      content_type = "PlainText"
    }
  }

  intent {
    intent_name    = "SampleIntent"
    intent_version = "1"
  }

  idle_session_ttl_in_seconds = 300
}

# Associate the Lex bot with the Connect instance
resource "aws_connect_bot_association" "example" {
  instance_id = aws_connect_instance.example.id

  lex_bot {
    name       = aws_lex_bot.example.name
    lex_region = "us-west-2"
  }
}