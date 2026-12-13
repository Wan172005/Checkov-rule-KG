provider "aws" {
  region = "us-east-1"
}

resource "aws_lex_intent" "order_pizza_intent" {
  name           = "OrderPizza"
  description    = "Intent to order a pizza for delivery"
  create_version = false

  sample_utterances = [
    "I want to order a pizza",
    "Can I get a pizza delivered?",
    "Order a pizza for me",
  ]

  fulfillment_activity {
    type = "ReturnIntent"
  }

  confirmation_prompt {
    max_attempts = 2

    message {
      content      = "You want a {PizzaType} pizza of size {PizzaSize} to be delivered at {DeliveryTime}. Is that correct?"
      content_type = "PlainText"
    }
  }

  rejection_statement {
    message {
      content      = "Okay, I will not place your order."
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
    name        = "PizzaSize"
    description = "The size of the pizza"
    priority    = 2

    slot_constraint   = "Required"
    slot_type         = "PizzaSizes"
    slot_type_version = "$$LATEST"

    sample_utterances = [
      "I want a {PizzaSize} pizza",
    ]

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

    slot_constraint   = "Required"
    slot_type         = "AMAZON.TIME"
    slot_type_version = "$$LATEST"

    sample_utterances = [
      "Deliver it at {DeliveryTime}",
    ]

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
  child_directed   = false
  create_version   = false
  locale           = "en-US"
  process_behavior = "BUILD"
  idle_session_ttl_in_seconds = 600

  abort_statement {
    message {
      content      = "Sorry, I am unable to assist with your pizza order at this time."
      content_type = "PlainText"
    }
  }

  clarification_prompt {
    max_attempts = 2

    message {
      content      = "I didn't understand that. Could you please repeat your request?"
      content_type = "PlainText"
    }
  }

  intent {
    intent_name    = aws_lex_intent.order_pizza_intent.name
    intent_version = "$LATEST"
  }

  voice_id = "Joanna"
}