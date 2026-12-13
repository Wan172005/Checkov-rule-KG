provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_role" "lex_role" {
  name = "LexBotRole"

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

resource "aws_lex_intent" "book_service_intent" {
  name           = "BookServiceIntent"
  description    = "Intent to book a service"
  create_version = false

  fulfillment_activity {
    type = "ReturnIntent"
  }

  sample_utterances = [
    "I want to book a service",
    "I need to schedule a service",
  ]

  slot {
    name        = "ServiceType"
    description = "The type of service to book"
    priority    = 1
    slot_constraint   = "Required"
    slot_type         = "AMAZON.LITERAL"
    slot_type_version = "$$LATEST"

    value_elicitation_prompt {
      max_attempts = 2

      message {
        content      = "What type of service would you like to book?"
        content_type = "PlainText"
      }
    }
  }

  slot {
    name        = "BookingDate"
    description = "The date for the service"
    priority    = 2
    slot_constraint   = "Required"
    slot_type         = "AMAZON.DATE"
    slot_type_version = "$$LATEST"

    value_elicitation_prompt {
      max_attempts = 2

      message {
        content      = "What date would you like to book the service?"
        content_type = "PlainText"
      }
    }
  }

  slot {
    name        = "BookingTime"
    description = "The time for the service"
    priority    = 3
    slot_constraint   = "Required"
    slot_type         = "AMAZON.TIME"
    slot_type_version = "$$LATEST"

    value_elicitation_prompt {
      max_attempts = 2

      message {
        content      = "What time would you like to book the service?"
        content_type = "PlainText"
      }
    }
  }
}

resource "aws_lex_bot" "multi_slot_bot" {
  name             = "MultiSlotBot"
  description      = "Bot to book services with multiple slots"
  child_directed   = false
  create_version   = false
  locale           = "en-US"
  process_behavior = "BUILD"
  idle_session_ttl_in_seconds = 600
  voice_id         = "Joanna"

  abort_statement {
    message {
      content      = "Sorry, I am unable to assist at this time."
      content_type = "PlainText"
    }
  }

  clarification_prompt {
    max_attempts = 2

    message {
      content      = "I didn't understand that. Could you please clarify?"
      content_type = "PlainText"
    }
  }

  intent {
    intent_name    = aws_lex_intent.book_service_intent.name
    intent_version = "$LATEST"
  }
}