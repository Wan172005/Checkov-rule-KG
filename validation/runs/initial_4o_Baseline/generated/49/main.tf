provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_role" "lex_bot_role" {
  name               = "lex_bot_role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Principal = {
          Service = "lex.amazonaws.com"
        }
        Effect    = "Allow"
        Sid       = "
      }
    ]
  })
}

resource "aws_lex_bot" "pizza_order_bot" {
  name                                             = "PizzaOrderBot"
  description                                      = "A bot for ordering pizzas"
  locale                                           = "en-US"
  child_directed                                   = false
  nlu_intent_confidence_threshold                  = 0.5
  voice_id                                         = "Joanna"
  idle_session_ttl_in_seconds                      = 300
  process_behavior                                 = "BUILD" 

  fulfillment_activity {
    code_hook {
      uri             = "arn:aws:lambda:us-east-1:123456789012:function:PizzaOrderLambda"
      message_version = "1.0"
    }
    type = "CodeHook"
  }

  clarification_prompt {
    max_attempts = 2

    messages {
      content = "I didn't quite catch that. Can you please repeat?"
      content_type = "PlainText"
    }
  }

  abort_statement {
    messages {
      content = "I'm sorry, I wasn't able to help you with that."
      content_type = "PlainText"
    }
  }
}