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

  tags = {
    created_by = "terraform"
  }
}

resource "aws_lex_bot" "trip_booking_bot" {
  name             = "TripBookingBot"
  description      = "Bot to help users book trips"
  child_directed   = false
  locale           = "en-US"
  process_behavior = "BUILD"
  voice_id         = "Joanna"
  create_version   = true
  detect_sentiment = true
  enable_model_improvements = true
  idle_session_ttl_in_seconds = 300
  nlu_intent_confidence_threshold = 0.8

  abort_statement {
    message {
      content      = "Sorry, I am unable to assist with your request at the moment."
      content_type = "PlainText"
    }
  }

  clarification_prompt {
    max_attempts = 3

    message {
      content      = "I didn't quite understand that. Could you please rephrase?"
      content_type = "PlainText"
    }
  }

  intent {
    intent_name    = aws_lex_intent.trip_booking_intent.name
    intent_version = aws_lex_intent.trip_booking_intent.version
  }
}

resource "aws_lex_intent" "trip_booking_intent" {
  name           = "BookTrip"
  description    = "Intent to book a trip for the user"
  create_version = true

  sample_utterances = [
    "I want to book a trip",
    "Book a flight for me",
    "I need to book a hotel",
    "Can you help me plan a trip?",
  ]

  fulfillment_activity {
    type = "ReturnIntent"
  }

  slot {
    name             = "Destination"
    description      = "The destination for the trip"
    slot_constraint  = "Required"
    slot_type        = "AMAZON.City"
    slot_type_version = "$$LATEST"
    priority         = 1

    value_elicitation_prompt {
      max_attempts = 3

      message {
        content      = "Where would you like to travel to?"
        content_type = "PlainText"
      }
    }
  }

  slot {
    name             = "TravelDate"
    description      = "The date of travel"
    slot_constraint  = "Required"
    slot_type        = "AMAZON.DATE"
    slot_type_version = "$$LATEST"
    priority         = 2

    value_elicitation_prompt {
      max_attempts = 3

      message {
        content      = "What date would you like to travel?"
        content_type = "PlainText"
      }
    }
  }

  slot {
    name             = "TravelMode"
    description      = "The mode of travel (e.g., flight, train, car)"
    slot_constraint  = "Optional"
    slot_type        = "AMAZON.TransportMode"
    slot_type_version = "$$LATEST"
    priority         = 3

    value_elicitation_prompt {
      max_attempts = 3

      message {
        content      = "How would you like to travel? (e.g., flight, train, car)"
        content_type = "PlainText"
      }
    }
  }
}