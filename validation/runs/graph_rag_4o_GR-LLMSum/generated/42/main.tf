provider "aws" {
  region = "us-west-2"
}

resource "aws_lex_bot" "example_bot" {
  name             = "ExampleBot"
  child_directed   = false
  description      = "An example bot created using Terraform"
  locale           = "en-US"
  process_behavior = "BUILD"
  create_version   = false
  idle_session_ttl_in_seconds = 300
  voice_id         = "Joanna"

  abort_statement {
    message {
      content      = "Sorry, I am unable to assist you at this time."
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
}