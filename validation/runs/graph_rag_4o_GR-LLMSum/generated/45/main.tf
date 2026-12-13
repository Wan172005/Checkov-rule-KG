provider "aws" {
  region = "us-east-1"
}

resource "aws_lex_intent" "order_pizza_intent" {
  name        = "OrderPizza"
  description = "Intent to order a pizza for delivery"

  sample_utterances = [
    "I want to order a pizza",
    "Can I get a pizza delivered?",
    "Order a {PizzaType} pizza",
  ]

  fulfillment_activity {
    type = "ReturnIntent"
  }

  conclusion_statement {
    message {
      content      = "Thank you! Your pizza order has been placed and will be delivered shortly."
      content_type = "PlainText"
    }
  }

  slot {
    name        = "PizzaType"
    description = "The type of pizza to order"
    priority    = 1

    slot_constraint   = "Required"
    slot_type         = "PizzaTypes"
    slot_type_version = "$$LATEST"

    value_elicitation_prompt {
      max_attempts = 2

      message {
        content      = "What type of pizza would you like to order?"
        content_type = "PlainText"
      }
    }
  }

  slot {
    name        = "PizzaSize"
    description = "The size of the pizza"
    priority    = 2

    slot_constraint   = "Required"
    slot_type         = "PizzaSizes"
    slot_type_version = "$$LATEST"

    value_elicitation_prompt {
      max_attempts = 2

      message {
        content      = "What size pizza would you like? Small, Medium, or Large?"
        content_type = "PlainText"
      }
    }
  }

  slot {
    name        = "DeliveryTime"
    description = "The time for pizza delivery"
    priority    = 3

    slot_constraint   = "Required"
    slot_type         = "AMAZON.TIME"
    slot_type_version = "$$LATEST"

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
  description      = "Bot to order pizzas for delivery"
  locale           = "en-US"
  process_behavior = "BUILD"
  child_directed   = false

  abort_statement {
    message {
      content      = "Sorry, I am unable to assist with your pizza order at this time."
      content_type = "PlainText"
    }
  }

  clarification_prompt {
    max_attempts = 2

    message {
      content      = "I didn't understand that. Can you please clarify your request?"
      content_type = "PlainText"
    }
  }

  intent {
    intent_name    = aws_lex_intent.order_pizza_intent.name
    intent_version = "$$LATEST"
  }

  idle_session_ttl_in_seconds = 600
  create_version              = false
  voice_id                    = "Joanna"
}