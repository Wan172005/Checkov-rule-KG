provider "aws" {
  region = "us-east-1"
}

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
}

resource "aws_lex_intent" "order_flowers_intent" {
  name           = "OrderFlowers"
  description    = "Intent to order flowers"
  create_version = false

  fulfillment_activity {
    type = "ReturnIntent"
  }

  slot {
    name              = "FlowerType"
    description       = "The type of flowers to order"
    slot_constraint   = "Required"
    slot_type         = "FlowerTypes"
    slot_type_version = "$$LATEST"
    priority          = 1

    value_elicitation_prompt {
      max_attempts = 2

      message {
        content      = "What type of flowers would you like to order?"
        content_type = "PlainText"
      }
    }
  }

  slot {
    name              = "PickupDate"
    description       = "The date to pick up the flowers"
    slot_constraint   = "Required"
    slot_type         = "AMAZON.DATE"
    slot_type_version = "$$LATEST"
    priority          = 2

    value_elicitation_prompt {
      max_attempts = 2

      message {
        content      = "What day do you want the flowers to be picked up?"
        content_type = "PlainText"
      }
    }
  }

  slot {
    name              = "PickupTime"
    description       = "The time to pick up the flowers"
    slot_constraint   = "Required"
    slot_type         = "AMAZON.TIME"
    slot_type_version = "$$LATEST"
    priority          = 3

    value_elicitation_prompt {
      max_attempts = 2

      message {
        content      = "What time do you want to pick up the flowers?"
        content_type = "PlainText"
      }
    }
  }
}

resource "aws_lex_bot" "order_flowers_bot" {
  name             = "OrderFlowersBot"
  description      = "Bot to order flowers"
  child_directed   = false
  locale           = "en-US"
  process_behavior = "BUILD"
  create_version   = false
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
    intent_name    = aws_lex_intent.order_flowers_intent.name
    intent_version = "$$LATEST"
  }
}