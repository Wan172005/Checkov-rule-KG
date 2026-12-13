provider "aws" {
  region = "us-east-1"
}

resource "aws_lex_intent" "order_pizza_intent" {
  name           = "OrderPizza"
  description    = "Intent to order a pizza for pick up"
  create_version = false

  sample_utterances = [
    "I would like to order a pizza",
    "Can I order a pizza?",
    "I want to pick up a pizza",
  ]

  fulfillment_activity {
    type = "ReturnIntent"
  }

  confirmation_prompt {
    max_attempts = 2

    message {
      content      = "Okay, your {PizzaType} pizza of size {PizzaSize} will be ready for pickup at {PickupTime}. Does this sound okay?"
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

    sample_utterances = [
      "I would like to order a {PizzaType} pizza",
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
      "I would like to order a {PizzaSize} pizza",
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
    name        = "PickupTime"
    description = "The time to pick up the pizza"
    priority    = 3

    sample_utterances = [
      "I would like to pick up my pizza at {PickupTime}",
    ]

    slot_constraint   = "Required"
    slot_type         = "AMAZON.TIME"
    slot_type_version = "$$LATEST"

    value_elicitation_prompt {
      max_attempts = 2

      message {
        content      = "At what time would you like to pick up your pizza?"
        content_type = "PlainText"
      }
    }
  }
}

resource "aws_lex_bot" "order_pizza_bot" {
  name             = "OrderPizzaBot"
  description      = "Bot to order pizza on behalf of a user"
  child_directed   = false
  create_version   = false
  locale           = "en-US"
  process_behavior = "BUILD"
  idle_session_ttl_in_seconds = 600

  abort_statement {
    message {
      content      = "Sorry, I am not able to assist at this time."
      content_type = "PlainText"
    }
  }

  clarification_prompt {
    max_attempts = 2

    message {
      content      = "I didn't understand you, what would you like to do?"
      content_type = "PlainText"
    }
  }

  intent {
    intent_name    = aws_lex_intent.order_pizza_intent.name
    intent_version = "$$LATEST"
  }
}