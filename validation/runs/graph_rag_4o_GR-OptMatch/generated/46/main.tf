provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_role" "lex_bot_role" {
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

resource "aws_lex_bot" "trip_booking_bot" {
  name             = "TripBookingBot"
  description      = "Bot for booking trips"
  child_directed   = false
  locale           = "en-US"
  process_behavior = "BUILD"
  voice_id         = "Joanna"
  enable_model_improvements = true
  nlu_intent_confidence_threshold = 0.8
  detect_sentiment = true
  idle_session_ttl_in_seconds = 300
  create_version   = true

  abort_statement {
    message {
      content      = "Sorry, I am unable to assist with your trip booking at this time."
      content_type = "PlainText"
    }
  }

  clarification_prompt {
    max_attempts = 3

    message {
      content      = "I didn't understand that. Could you please clarify?"
      content_type = "PlainText"
    }
  }

  intent {
    intent_name    = "BookTrip"
    intent_version = "1"
  }

  intent {
    intent_name    = "CancelTrip"
    intent_version = "1"
  }

  intent {
    intent_name    = "GetTripDetails"
    intent_version = "1"
  }
}