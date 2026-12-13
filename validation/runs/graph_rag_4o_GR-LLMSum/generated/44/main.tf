provider "aws" {
  region = "us-east-1"
}

resource "aws_lex_intent" "order_pizza_intent" {
  name           = "OrderPizza"
  description    = "Intent to order a pizza"
  create_version = false

  sample_utterances = [
    "I want to order a pizza",
    "Order {Quantity} {PizzaSize} pizzas",
    "I would like a {PizzaType} pizza",
  ]

  fulfillment_activity {
    type = "ReturnIntent"
  }

  slot {
    name              = "PizzaSize"
    description       = "The size of the pizza"
    priority          = 1
    slot_constraint   = "Required"
    slot_type         = "PizzaSizes"
    slot_type_version = "$$LATEST"

    value_elicitation_prompt {
      max_attempts = 2

      message {
        content      = "What size of pizza would you like? (Small, Medium, Large)"
        content_type = "PlainText"
      }
    }
  }

  slot {
    name              = "Quantity"
    description       = "The number of pizzas to order"
    priority          = 2
    slot_constraint   = "Required"
    slot_type         = "AMAZON.NUMBER"
    slot_type_version = "$$LATEST"

    value_elicitation_prompt {
      max_attempts = 2

      message {
        content      = "How many pizzas would you like to order?"
        content_type = "PlainText"
      }
    }
  }

  slot {
    name              = "PizzaType"
    description       = "The type of pizza"
    priority          = 3
    slot_constraint   = "Required"
    slot_type         = "PizzaTypes"
    slot_type_version = "$$LATEST"

    value_elicitation_prompt {
      max_attempts = 2

      message {
        content      = "What type of pizza would you like? (e.g., Pepperoni, Veggie, Cheese)"
        content_type = "PlainText"
      }
    }
  }

  follow_up_prompt {
    prompt {
      max_attempts = 2

      message {
        content      = "Would you like to order a drink with your pizza?"
        content_type = "PlainText"
      }
    }

    rejection_statement {
      message {
        content      = "Okay, no drinks will be added to your order."
        content_type = "PlainText"
      }
    }
  }
}

resource "aws_lex_bot" "order_pizza_bot" {
  name             = "OrderPizzaBot"
  description      = "Bot to order pizza"
  locale           = "en-US"
  child_directed   = false
  create_version   = false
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