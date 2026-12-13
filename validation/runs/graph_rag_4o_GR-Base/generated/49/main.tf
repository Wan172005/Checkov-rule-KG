provider "aws" {
  region = "us-east-1"
}

resource "aws_lex_intent" "order_pizza_intent" {
  name           = "OrderPizza"
  description    = "Intent to order a pizza for pick up"
  create_version = false

  fulfillment_activity {
    type = "ReturnIntent"
  }

  sample_utterances = [
    "I would like to order a pizza",
    "I want to pick up a pizza",
    "Order a pizza for me",
  ]

  slot {
    description = "The type of pizza to order"
    name        = "PizzaType"
    priority    = 1

    sample_utterances = [
      "I would like to order {PizzaType}",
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
    description = "The date to pick up the pizza"
    name        = "PickupDate"
    priority    = 2

    sample_utterances = [
      "I would like to order {PizzaType}",
    ]

    slot_constraint   = "Required"
    slot_type         = "AMAZON.DATE"
    slot_type_version = "$$LATEST"

    value_elicitation_prompt {
      max_attempts = 2

      message {
        content      = "What day do you want the {PizzaType} to be picked up?"
        content_type = "PlainText"
      }
    }
  }

  slot {
    description = "The time to pick up the pizza"
    name        = "PickupTime"
    priority    = 3

    sample_utterances = [
      "I would like to order {PizzaType}",
    ]

    slot_constraint   = "Required"
    slot_type         = "AMAZON.TIME"
    slot_type_version = "$$LATEST"

    value_elicitation_prompt {
      max_attempts = 2

      message {
        content      = "Pick up the {PizzaType} at what time on {PickupDate}?"
        content_type = "PlainText"
      }
    }
  }
}

resource "aws_lex_bot" "order_pizza_bot" {
  name                          = "OrderPizzaBot"
  description                   = "Bot to order pizzas on behalf of a user"
  child_directed                = false
  locale                        = "en-US"
  process_behavior              = "BUILD"
  nlu_intent_confidence_threshold = 0.5
  idle_session_ttl_in_seconds   = 600
  create_version                = false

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