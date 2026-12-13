provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_role" "lex_role" {
  name = "lex_bot_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "lex.amazonaws.com"
        }
      },
    ]
  })
}

resource "aws_lex_intent" "order_flowers_intent" {
  name        = "OrderFlowers"
  description = "Intent to order flowers"

  fulfillment_activity {
    type = "ReturnIntent"
  }

  sample_utterances = [
    "I want to order flowers",
    "Can I pick up some flowers?",
  ]

  slot {
    name              = "FlowerType"
    description       = "Type of flowers to order"
    slot_constraint   = "Required"
    slot_type         = "FlowerTypes"
    slot_type_version = "$LATEST"
    priority          = 1

    value_elicitation_prompt {
      max_attempts = 3

      message {
        content      = "What type of flowers would you like to order?"
        content_type = "PlainText"
      }
    }
  }

  slot {
    name              = "PickupDate"
    description       = "Date to pick up the flowers"
    slot_constraint   = "Required"
    slot_type         = "AMAZON.DATE"
    slot_type_version = "$LATEST"
    priority          = 2

    value_elicitation_prompt {
      max_attempts = 3

      message {
        content      = "What date would you like to pick up the flowers?"
        content_type = "PlainText"
      }
    }
  }

  slot {
    name              = "PickupTime"
    description       = "Time to pick up the flowers"
    slot_constraint   = "Required"
    slot_type         = "AMAZON.TIME"
    slot_type_version = "$LATEST"
    priority          = 3

    value_elicitation_prompt {
      max_attempts = 3

      message {
        content      = "What time would you like to pick up the flowers?"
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
  voice_id         = "Salli"

  abort_statement {
    message {
      content      = "Sorry, I am unable to assist at this time."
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
    intent_name    = aws_lex_intent.order_flowers_intent.name
    intent_version = "$LATEST"
  }

  idle_session_ttl_in_seconds = 600
}