provider "aws" {
  region = "us-east-1"
}

resource "aws_lex_intent" "order_pizza_intent" {
  name        = "OrderPizza"
  description = "Intent to order a pizza for delivery"

  sample_utterances = [
    "I would like to order a pizza",
    "Can I get a pizza delivered?",
    "Order a pizza for me",
  ]

  fulfillment_activity {
    type = "ReturnIntent"
  }

  conclusion_statement {
    message {
      content      = "Your pizza order has been placed successfully. Thank you!"
      content_type = "PlainText"
    }
  }

  slot {
    name        = "PizzaType"
    description = "The type of pizza to order"
    priority    = 1

    sample_utterances = [
      "I want a {PizzaType} pizza",
    ]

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

    sample_utterances = [
      "I want a {PizzaSize} pizza",
    ]

    slot_constraint   = "Required"
    slot_type         = "PizzaSizes"
    slot_type_version = "$$LATEST"

    value_elicitation_prompt {
      max_attempts = 2

      message {
        content      = "What size of pizza would you like to order?"
        content_type = "PlainText"
      }
    }
  }

  slot {
    name        = "DeliveryTime"
    description = "The time for pizza delivery"
    priority    = 3

    sample_utterances = [
      "Deliver the pizza at {DeliveryTime}",
    ]

    slot_constraint   = "Required"
    slot_type         = "AMAZON.TIME"
    slot_type_version = "$$LATEST"

    value_elicitation_prompt {
      max_attempts = 2

      message {
        content      = "At what time should the pizza be delivered?"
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
      content      = "Sorry, I am not able to assist at this time."
      content_type = "PlainText"
    }
  }

  intent {
    intent_name    = aws_lex_intent.order_pizza_intent.name
    intent_version = "$$LATEST"
  }

  idle_session_ttl_in_seconds = 600
  voice_id                    = "Joanna"
}