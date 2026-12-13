provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_role" "lex_bot_role" {
  name = "LexBotRole"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Effect    = "Allow"
        Principal = {
          Service = "lex.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_lex_bot" "pizza_order_bot" {
  name        = "PizzaOrderBot"
  description = "Bot for ordering pizzas"
  locale      = "en-US"
  child_directed = false

  intents = [
    aws_lex_intent.order_pizza_intent.id,
    aws_lex_intent.cancel_order_intent.id,
    aws_lex_intent.track_order_intent.id,
    aws_lex_intent.modify_order_intent.id,
    aws_lex_intent.help_intent.id
  ]

  voice_id = "Joanna"
  role_arn = aws_iam_role.lex_bot_role.arn
}

resource "aws_lex_intent" "order_pizza_intent" {
  name           = "OrderPizza"
  description    = "Intent to order a pizza"
  create_version = false

  sample_utterances = [
    "I want to order a pizza",
    "Can I get a pizza?",
    "Order pizza for me",
  ]

  fulfillment_activity {
    type = "ReturnIntent"
  }

  slot {
    name        = "PizzaType"
    description = "Type of pizza to order"
    priority    = 1
    slot_constraint = "Required"
    slot_type   = "PizzaTypes"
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
    description = "Size of the pizza"
    priority    = 2
    slot_constraint = "Required"
    slot_type   = "PizzaSizes"
    slot_type_version = "$$LATEST"

    value_elicitation_prompt {
      max_attempts = 2

      message {
        content      = "What size of pizza would you like?"
        content_type = "PlainText"
      }
    }
  }

  slot {
    name        = "DeliveryTime"
    description = "Time for pizza delivery"
    priority    = 3
    slot_constraint = "Required"
    slot_type   = "AMAZON.TIME"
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

resource "aws_lex_intent" "cancel_order_intent" {
  name           = "CancelOrder"
  description    = "Intent to cancel a pizza order"
  create_version = false

  sample_utterances = [
    "Cancel my order",
    "I want to cancel my pizza order",
    "Can you cancel my order?",
  ]

  fulfillment_activity {
    type = "ReturnIntent"
  }
}

resource "aws_lex_intent" "track_order_intent" {
  name           = "TrackOrder"
  description    = "Intent to track a pizza order"
  create_version = false

  sample_utterances = [
    "Track my order",
    "Where is my pizza?",
    "Can you tell me the status of my order?",
  ]

  fulfillment_activity {
    type = "ReturnIntent"
  }
}

resource "aws_lex_intent" "modify_order_intent" {
  name           = "ModifyOrder"
  description    = "Intent to modify a pizza order"
  create_version = false

  sample_utterances = [
    "Modify my order",
    "I want to change my pizza order",
    "Can you update my order?",
  ]

  fulfillment_activity {
    type = "ReturnIntent"
  }
}

resource "aws_lex_intent" "help_intent" {
  name           = "Help"
  description    = "Intent to provide help"
  create_version = false

  sample_utterances = [
    "Help me",
    "I need assistance",
    "Can you help me?",
  ]

  fulfillment_activity {
    type = "ReturnIntent"
  }
}