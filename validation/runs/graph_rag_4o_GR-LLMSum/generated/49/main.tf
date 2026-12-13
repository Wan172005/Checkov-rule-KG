provider "aws" {
  region = "us-east-1"
}

resource "aws_lex_intent" "order_pizza_intent" {
  name        = "OrderPizza"
  description = "Intent to order a pizza"

  sample_utterances = [
    "I want to order a pizza",
    "Can I get a pizza?",
    "Order a {PizzaSize} {PizzaType} pizza for me",
  ]

  fulfillment_activity {
    type = "ReturnIntent"
  }

  slot {
    name             = "PizzaSize"
    description      = "The size of the pizza"
    priority         = 1
    slot_constraint  = "Required"
    slot_type        = "PizzaSizes"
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
    name             = "PizzaType"
    description      = "The type of pizza"
    priority         = 2
    slot_constraint  = "Required"
    slot_type        = "PizzaTypes"
    slot_type_version = "$$LATEST"

    value_elicitation_prompt {
      max_attempts = 2

      message {
        content      = "What type of pizza would you like? Pepperoni, Cheese, or Veggie?"
        content_type = "PlainText"
      }
    }
  }

  slot {
    name             = "DeliveryTime"
    description      = "The time for pizza delivery"
    priority         = 3
    slot_constraint  = "Required"
    slot_type        = "AMAZON.TIME"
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
  description      = "Bot to order pizzas for users"
  locale           = "en-US"
  child_directed   = false
  process_behavior = "BUILD"
  enable_model_improvements = true
  nlu_intent_confidence_threshold = 0.5
  idle_session_ttl_in_seconds = 600
  voice_id         = "Joanna"

  abort_statement {
    message {
      content      = "Sorry, I am unable to assist with your request at the moment."
      content_type = "PlainText"
    }
  }

  clarification_prompt {
    max_attempts = 2

    message {
      content      = "I didn't quite understand that. Could you please repeat?"
      content_type = "PlainText"
    }
  }

  intent {
    intent_name    = aws_lex_intent.order_pizza_intent.name
    intent_version = "$$LATEST"
  }
}