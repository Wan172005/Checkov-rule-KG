provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_role" "lex_role" {
  name = "lex_bot_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "lex.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_lex_intent" "order_pizza_intent" {
  name           = "OrderPizza"
  description    = "Intent to order a pizza"
  create_version = false

  sample_utterances = [
    "I want to order a pizza",
    "Order a pizza for me",
    "Can I get a pizza?",
  ]

  fulfillment_activity {
    type = "ReturnIntent"
  }

  conclusion_statement {
    message {
      content      = "Thank you for your order! Your pizza will be delivered shortly."
      content_type = "PlainText"
    }
  }

  slot {
    name              = "PizzaType"
    description       = "The type of pizza to order"
    slot_constraint   = "Required"
    slot_type         = "PizzaTypes"
    slot_type_version = "$$LATEST"
    priority          = 1

    sample_utterances = [
      "I want a {PizzaType} pizza",
    ]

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
    slot_type         = "AMAZON.FoodSize"
    slot_type_version = "$$LATEST"
    priority          = 2

    sample_utterances = [
      "I want a {PizzaSize} pizza",
    ]

    value_elicitation_prompt {
      max_attempts = 2

      message {
        content      = "What size pizza would you like? Small, medium, or large?"
        content_type = "PlainText"
      }
    }
  }

  slot {
    name              = "DeliveryTime"
    description       = "The time for pizza delivery"
    slot_constraint   = "Required"
    slot_type         = "AMAZON.TIME"
    slot_type_version = "$$LATEST"
    priority          = 3

    sample_utterances = [
      "Deliver it at {DeliveryTime}",
    ]

    value_elicitation_prompt {
      max_attempts = 2

      message {
        content      = "What time should we deliver your pizza?"
        content_type = "PlainText"
      }
    }
  }
}

resource "aws_lex_bot" "order_pizza_bot" {
  name             = "OrderPizzaBot"
  description      = "Bot to order pizzas on behalf of a user"
  locale           = "en-US"
  child_directed   = false
  create_version   = false
  process_behavior = "BUILD"
  idle_session_ttl_in_seconds = 600

  abort_statement {
    message {
      content      = "Sorry, I am unable to assist with your request at this time."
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
    intent_name    = aws_lex_intent.order_pizza_intent.name
    intent_version = "$LATEST"
  }

  voice_id = "Joanna"
}