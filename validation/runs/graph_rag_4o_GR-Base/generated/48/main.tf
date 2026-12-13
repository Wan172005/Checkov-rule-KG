provider "aws" {
  region = "us-east-1"
}

# IAM Role for Lex Bot
resource "aws_iam_role" "lex_bot_role" {
  name = "lex_bot_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Sid    = ""
        Principal = {
          Service = "lex.amazonaws.com"
        }
      },
    ]
  })

  tags = {
    created_by = "terraform"
  }
}

# Lex Intent for Ordering Pizzas
resource "aws_lex_intent" "order_pizza_intent" {
  name        = "OrderPizza"
  description = "Intent to order a pizza for pickup"

  fulfillment_activity {
    type = "ReturnIntent"
  }

  sample_utterances = [
    "I want to order a pizza",
    "Can I get a pizza?",
    "Order pizza for me",
  ]

  # Slot for Pizza Type
  slot {
    name                = "PizzaType"
    description         = "The type of pizza to order"
    slot_constraint     = "Required"
    slot_type           = "PizzaTypes"
    slot_type_version   = "$$LATEST"
    priority            = 1
    sample_utterances   = ["I want a {PizzaType} pizza"]

    value_elicitation_prompt {
      max_attempts = 2
      message {
        content      = "What type of pizza would you like to order?"
        content_type = "PlainText"
      }
    }
  }

  # Slot for Pizza Size
  slot {
    name                = "PizzaSize"
    description         = "The size of the pizza"
    slot_constraint     = "Required"
    slot_type           = "PizzaSizes"
    slot_type_version   = "$$LATEST"
    priority            = 2
    sample_utterances   = ["I want a {PizzaSize} pizza"]

    value_elicitation_prompt {
      max_attempts = 2
      message {
        content      = "What size pizza would you like? Small, Medium, or Large?"
        content_type = "PlainText"
      }
    }
  }

  # Slot for Pickup Time
  slot {
    name                = "PickupTime"
    description         = "The time to pick up the pizza"
    slot_constraint     = "Required"
    slot_type           = "AMAZON.TIME"
    slot_type_version   = "$$LATEST"
    priority            = 3
    sample_utterances   = ["I want to pick up the pizza at {PickupTime}"]

    value_elicitation_prompt {
      max_attempts = 2
      message {
        content      = "What time would you like to pick up your pizza?"
        content_type = "PlainText"
      }
    }
  }
}

# Lex Bot for Ordering Pizzas
resource "aws_lex_bot" "order_pizza_bot" {
  name             = "OrderPizzaBot"
  description      = "Bot to order pizzas for kids"
  child_directed   = true
  locale           = "en-US"
  process_behavior = "BUILD"
  voice_id         = "Joanna"
  idle_session_ttl_in_seconds = 300

  abort_statement {
    message {
      content      = "Sorry, I am unable to assist with your pizza order at this time."
      content_type = "PlainText"
    }
  }

  clarification_prompt {
    max_attempts = 2
    message {
      content      = "I didn't understand that. Could you please repeat?"
      content_type = "PlainText"
    }
  }

  intent {
    intent_name    = aws_lex_intent.order_pizza_intent.name
    intent_version = "$$LATEST"
  }

  role_arn = aws_iam_role.lex_bot_role.arn
}