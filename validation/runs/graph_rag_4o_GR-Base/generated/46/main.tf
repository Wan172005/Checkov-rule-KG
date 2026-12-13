provider "aws" {
  region = "us-east-1"
}

resource "aws_lex_bot" "book_trip_bot" {
  name             = "BookTripBot"
  description      = "Bot to assist users in booking trips"
  child_directed   = false
  locale           = "en-US"
  process_behavior = "BUILD"
  create_version   = false
  idle_session_ttl_in_seconds = 600

  abort_statement {
    message {
      content      = "Sorry, I am unable to assist with your request at this time."
      content_type = "PlainText"
    }
  }

  clarification_prompt {
    max_attempts = 3

    message {
      content      = "I didn't quite understand that. Could you please clarify?"
      content_type = "PlainText"
    }
  }

  intent {
    intent_name    = aws_lex_intent.book_trip_intent.name
    intent_version = aws_lex_intent.book_trip_intent.version
  }

  voice_id = "Joanna"
}

resource "aws_lex_intent" "book_trip_intent" {
  name           = "BookTripIntent"
  description    = "Intent to book a trip for a user"
  create_version = false

  sample_utterances = [
    "I want to book a trip",
    "Can you help me book a trip?",
    "I need to book a flight and hotel",
  ]

  fulfillment_activity {
    type = "ReturnIntent"
  }

  confirmation_prompt {
    max_attempts = 2

    message {
      content      = "You want to book a trip to {Destination} on {TravelDate}. Is that correct?"
      content_type = "PlainText"
    }
  }

  rejection_statement {
    message {
      content      = "Okay, I will not proceed with booking your trip."
      content_type = "PlainText"
    }
  }

  slot {
    name        = "Destination"
    description = "The destination for the trip"
    priority    = 1
    slot_constraint   = "Required"
    slot_type         = "AMAZON.City"
    slot_type_version = "$$LATEST"

    sample_utterances = [
      "I want to go to {Destination}",
      "Book a trip to {Destination}",
    ]

    value_elicitation_prompt {
      max_attempts = 2

      message {
        content      = "Where would you like to travel to?"
        content_type = "PlainText"
      }
    }
  }

  slot {
    name        = "TravelDate"
    description = "The date of travel"
    priority    = 2
    slot_constraint   = "Required"
    slot_type         = "AMAZON.DATE"
    slot_type_version = "$$LATEST"

    sample_utterances = [
      "I want to travel on {TravelDate}",
      "Book a trip for {TravelDate}",
    ]

    value_elicitation_prompt {
      max_attempts = 2

      message {
        content      = "What date would you like to travel?"
        content_type = "PlainText"
      }
    }
  }

  slot {
    name        = "TravelTime"
    description = "The time of travel"
    priority    = 3
    slot_constraint   = "Optional"
    slot_type         = "AMAZON.TIME"
    slot_type_version = "$$LATEST"

    sample_utterances = [
      "I want to travel at {TravelTime}",
      "Book a trip for {TravelTime}",
    ]

    value_elicitation_prompt {
      max_attempts = 2

      message {
        content      = "What time would you like to travel?"
        content_type = "PlainText"
      }
    }
  }
}