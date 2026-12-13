provider "aws" {
  region = "us-east-1"
}

resource "aws_lex_bot" "order_pizza_bot" {
  name                        = "OrderPizzaBot"
  description                 = "Bot to order pizzas on behalf of a user"
  locale                      = "en-US"
  voice_id                    = "Salli"
  process_behavior            = "BUILD"
  child_directed              = false
  idle_session_ttl_in_seconds = 600
  create_version              = false

  clarification_prompt {
    max_attempts = 2

    message {
      content      = "I didn't understand you, what would you like to do?"
      content_type = "PlainText"
    }
  }

  abort_statement {
    message {
      content      = "Sorry, I am not able to assist at this time."
      content_type = "PlainText"
    }
  }

  intent {
    intent_name    = "OrderPizza"
    intent_version = "1"
  }

  conclusion_statement {
    message {
      content      = "Thank you for your order! Your pizza will be delivered shortly."
      content_type = "PlainText"
    }
  }
}