provider "aws" {
  region = "us-east-1"
}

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
          Service = "lex.amazonaws.com"
        }
      },
    ]
  })
}

resource "aws_lex_intent" "order_pizza_intent" {
  name           = "OrderPizza"
  description    = "Intent to order a pizza for kids"
  create_version = false

  sample_utterances = [
    "I want to order a pizza",
    "Can I get a pizza?",
    "Order a pizza for me",
  ]

  fulfillment_activity {
    type = "ReturnIntent"
  }

  slot {
    name              = "PizzaType"
    description       = "The type of pizza to order"
    slot_constraint   = "Required"
    slot_type         = "PizzaTypes"
    slot_type_version = "$$LATEST"
    priority          = 1

    value_elicitation_prompt {
      max_attempts = 2

      message {
        content      = "What type of pizza would you like to order?"
        content_type = "PlainText"
      }
    }
  }

  slot {
    name              = "PizzaSize"
    description       = "The size of the pizza"
    slot_constraint   = "Required"
    slot_type         = "AMAZON.Food"
    slot_type_version = "$$LATEST"
    priority          = 2

    value_elicitation_prompt {
      max_attempts = 2

      message {
        content      = "What size of pizza would you like?"
        content_type = "PlainText"
      }
    }
  }

  slot {
    name              = "PickupTime"
    description       = "The time to pick up the pizza"
    slot_constraint   = "Required"
    slot_type         = "AMAZON.TIME"
    slot_type_version = "$$LATEST"
    priority          = 3

    value_elicitation_prompt {
      max_attempts = 2

      message {
        content      = "What time should the pizza be ready for pickup?"
        content_type = "PlainText"
      }
    }
  }
}

resource "aws_lex_bot" "order_pizza_bot" {
  name             = "OrderPizzaBot"
  description      = "Bot to order pizzas for kids"
  child_directed   = true
  locale           = "en-US"
  process_behavior = "BUILD"
  voice_id         = "Joanna"
  create_version   = false

  abort_statement {
    message {
      content      = "Sorry, I am not able to assist at this time."
      content_type = "PlainText"
    }
  }

  intent {
    intent_name    = aws_lex_intent.order_pizza_intent.name
    intent_version = "$$LATEST"
  }

  idle_session_ttl_in_seconds = 300
}