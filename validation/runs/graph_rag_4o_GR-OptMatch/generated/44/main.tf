provider "aws" {
  region = "us-east-1"
}

resource "aws_lex_intent" "order_pizza_intent" {
  name        = "OrderPizza"
  description = "Intent to order a pizza for delivery"

  sample_utterances = [
    "I want to order a pizza",
    "Can I get a pizza delivered?",
    "Order a pizza for me",
  ]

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
        content      = "What size pizza would you like?"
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

  fulfillment_activity {
    type = "ReturnIntent"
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
  description      = "Bot to order pizza for delivery"
  child_directed   = false
  locale           = "en-US"
  process_behavior = "BUILD"

  abort_statement {
    message {
      content      = "Sorry, I am unable to assist with your request at the moment."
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
    intent_version = "$$LATEST"
  }

  idle_session_ttl_in_seconds = 300
  voice_id                    = "Joanna"
}