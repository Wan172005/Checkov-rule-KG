provider "aws" {
  region = "us-east-1"
}

resource "aws_lex_intent" "order_pizza_intent" {
  name           = "OrderPizzaIntent"
  description    = "Intent to order a pizza"
  create_version = true

  sample_utterances = [
    "I want to order a pizza",
    "Order a pizza for me",
    "I would like to order pizza",
  ]

  fulfillment_activity {
    type = "ReturnIntent"
  }

  slot {
    name              = "PizzaType"
    description       = "Type of pizza to order"
    slot_constraint   = "Required"
    slot_type         = "PizzaTypes"
    slot_type_version = "$$LATEST"
    priority          = 1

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
    description       = "Size of the pizza"
    slot_constraint   = "Required"
    slot_type         = "PizzaSizes"
    slot_type_version = "$$LATEST"
    priority          = 2

    value_elicitation_prompt {
      max_attempts = 2

      message {
        content      = "What size of pizza would you like?"
        content_type = "PlainText"
      }
    }
  }

  slot {
    name              = "DeliveryTime"
    description       = "Time for pizza delivery"
    slot_constraint   = "Required"
    slot_type         = "AMAZON.TIME"
    slot_type_version = "$$LATEST"
    priority          = 3

    value_elicitation_prompt {
      max_attempts = 2

      message {
        content      = "What time should we deliver your pizza?"
        content_type = "PlainText"
      }
    }
  }
}

resource "aws_lex_intent" "cancel_order_intent" {
  name           = "CancelOrderIntent"
  description    = "Intent to cancel a pizza order"
  create_version = true

  sample_utterances = [
    "Cancel my order",
    "I want to cancel my pizza order",
    "Cancel the order",
  ]

  fulfillment_activity {
    type = "ReturnIntent"
  }

  rejection_statement {
    message {
      content      = "Okay, I will not cancel your order."
      content_type = "PlainText"
    }
  }
}

resource "aws_lex_intent" "track_order_intent" {
  name           = "TrackOrderIntent"
  description    = "Intent to track a pizza order"
  create_version = true

  sample_utterances = [
    "Track my order",
    "Where is my pizza?",
    "Track my pizza order",
  ]

  fulfillment_activity {
    type = "ReturnIntent"
  }
}

resource "aws_lex_intent" "provide_feedback_intent" {
  name           = "ProvideFeedbackIntent"
  description    = "Intent to provide feedback"
  create_version = true

  sample_utterances = [
    "I want to give feedback",
    "Provide feedback",
    "Give feedback about my order",
  ]

  fulfillment_activity {
    type = "ReturnIntent"
  }
}

resource "aws_lex_intent" "help_intent" {
  name           = "HelpIntent"
  description    = "Intent to provide help or guidance"
  create_version = true

  sample_utterances = [
    "I need help",
    "Help me",
    "What can you do?",
  ]

  fulfillment_activity {
    type = "ReturnIntent"
  }
}

resource "aws_lex_bot" "pizza_order_bot" {
  name           = "PizzaOrderBot"
  description    = "Bot for ordering pizzas"
  locale         = "en-US"
  child_directed = false

  intent {
    intent_name = aws_lex_intent.order_pizza_intent.name
    intent_version = aws_lex_intent.order_pizza_intent.version
  }

  intent {
    intent_name = aws_lex_intent.cancel_order_intent.name
    intent_version = aws_lex_intent.cancel_order_intent.version
  }

  intent {
    intent_name = aws_lex_intent.track_order_intent.name
    intent_version = aws_lex_intent.track_order_intent.version
  }

  intent {
    intent_name = aws_lex_intent.provide_feedback_intent.name
    intent_version = aws_lex_intent.provide_feedback_intent.version
  }

  intent {
    intent_name = aws_lex_intent.help_intent.name
    intent_version = aws_lex_intent.help_intent.version
  }

  clarification_prompt {
    max_attempts = 3

    message {
      content      = "Sorry, I didn't understand that. Can you please repeat?"
      content_type = "PlainText"
    }
  }

  abort_statement {
    message {
      content      = "Okay, I couldn't help you this time. Goodbye!"
      content_type = "PlainText"
    }
  }
}