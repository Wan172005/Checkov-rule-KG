provider "aws" {
  region = "us-east-1"
}

resource "aws_lex_intent" "order_pizza_intent" {
  name           = "OrderPizza"
  description    = "Intent to order a pizza"
  create_version = false

  sample_utterances = [
    "I want to order a pizza",
    "Order a pizza",
    "I would like to order {PizzaSize} {PizzaType} pizza",
    "Order {Quantity} {PizzaSize} pizzas",
  ]

  fulfillment_activity {
    type = "ReturnIntent"
  }

  slot {
    name              = "PizzaSize"
    description       = "The size of the pizza"
    slot_constraint   = "Required"
    slot_type         = "PizzaSizes"
    slot_type_version = "$$LATEST"
    priority          = 1

    value_elicitation_prompt {
      max_attempts = 2

      message {
        content      = "What size of pizza would you like to order?"
        content_type = "PlainText"
      }
    }
  }

  slot {
    name              = "PizzaType"
    description       = "The type of pizza"
    slot_constraint   = "Required"
    slot_type         = "PizzaTypes"
    slot_type_version = "$$LATEST"
    priority          = 2

    value_elicitation_prompt {
      max_attempts = 2

      message {
        content      = "What type of pizza would you like to order?"
        content_type = "PlainText"
      }
    }
  }

  slot {
    name              = "Quantity"
    description       = "The number of pizzas to order"
    slot_constraint   = "Required"
    slot_type         = "AMAZON.NUMBER"
    slot_type_version = "$$LATEST"
    priority          = 3

    value_elicitation_prompt {
      max_attempts = 2

      message {
        content      = "How many pizzas would you like to order?"
        content_type = "PlainText"
      }
    }
  }
}

resource "aws_lex_bot" "order_pizza_bot" {
  name             = "OrderPizzaBot"
  description      = "Bot to order pizzas"
  child_directed   = false
  locale           = "en-US"
  process_behavior = "BUILD"
  enable_model_improvements = true
  nlu_intent_confidence_threshold = 0.5
  voice_id         = "Joanna"
  idle_session_ttl_in_seconds = 600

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
}