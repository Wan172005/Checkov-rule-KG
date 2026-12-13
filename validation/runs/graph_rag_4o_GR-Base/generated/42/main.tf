provider "aws" {
  region = "us-west-2"
}

resource "aws_lex_bot" "sample_bot" {
  name             = "SampleBot"
  description      = "A sample Amazon Lex bot created using Terraform"
  child_directed   = false
  locale           = "en-US"
  process_behavior = "BUILD"
  idle_session_ttl_in_seconds = 600

  abort_statement {
    message {
      content      = "Sorry, I am unable to assist you at this time."
      content_type = "PlainText"
    }
  }

  intent {
    intent_name    = "SampleIntent"
    intent_version = "1"
  }

  clarification_prompt {
    max_attempts = 3

    message {
      content      = "I didn't quite understand that. Could you please repeat?"
      content_type = "PlainText"
    }
  }

  create_version = false
}