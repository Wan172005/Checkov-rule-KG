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
}

# Intent with multiple slots
resource "aws_lex_intent" "book_appointment_intent" {
  name           = "BookAppointment"
  description    = "Intent to book an appointment"
  create_version = false

  sample_utterances = [
    "I want to book an appointment",
    "Schedule an appointment for me",
    "Book a meeting",
  ]

  fulfillment_activity {
    type = "ReturnIntent"
  }

  slot {
    name              = "AppointmentDate"
    description       = "The date of the appointment"
    slot_constraint   = "Required"
    slot_type         = "AMAZON.DATE"
    slot_type_version = "$LATEST"
    priority          = 1

    value_elicitation_prompt {
      max_attempts = 3

      message {
        content      = "What date would you like to book the appointment?"
        content_type = "PlainText"
      }
    }
  }

  slot {
    name              = "AppointmentTime"
    description       = "The time of the appointment"
    slot_constraint   = "Required"
    slot_type         = "AMAZON.TIME"
    slot_type_version = "$LATEST"
    priority          = 2

    value_elicitation_prompt {
      max_attempts = 3

      message {
        content      = "What time would you like to book the appointment?"
        content_type = "PlainText"
      }
    }
  }

  slot {
    name              = "AppointmentType"
    description       = "The type of appointment"
    slot_constraint   = "Optional"
    slot_type         = "AMAZON.LITERAL"
    slot_type_version = "$LATEST"
    priority          = 3

    value_elicitation_prompt {
      max_attempts = 3

      message {
        content      = "What type of appointment is this?"
        content_type = "PlainText"
      }
    }
  }
}

# Lex Bot
resource "aws_lex_bot" "appointment_bot" {
  name             = "AppointmentBot"
  description      = "Bot to book appointments"
  child_directed   = false
  create_version   = false
  locale           = "en-US"
  process_behavior = "BUILD"
  idle_session_ttl_in_seconds = 300

  abort_statement {
    message {
      content      = "Sorry, I couldn't help you with that."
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
    intent_name    = aws_lex_intent.book_appointment_intent.name
    intent_version = "$LATEST"
  }

  voice_id = "Joanna"
}