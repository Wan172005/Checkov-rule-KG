provider "aws" {
  region = "us-east-1"
}

# IAM Role for Lambda Function
resource "aws_iam_role" "lambda_execution_role" {
  name = "lambda_execution_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
      },
    ]
  })

  tags = {
    Name = "LambdaExecutionRole"
  }
}

# IAM Policy for Lambda Function
resource "aws_iam_role_policy" "lambda_policy" {
  name   = "lambda_policy"
  role   = aws_iam_role.lambda_execution_role.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Effect   = "Allow"
        Resource = "arn:aws:logs:*:*:*"
      },
    ]
  })
}

# Lambda Function for Fulfillment Activity
resource "aws_lambda_function" "fulfillment_function" {
  function_name = "trip_booking_fulfillment"
  runtime       = "nodejs18.x"
  handler       = "index.handler"
  role          = aws_iam_role.lambda_execution_role.arn

  filename         = "lambda_function_payload.zip"
  source_code_hash = filebase64sha256("lambda_function_payload.zip")

  environment {
    variables = {
      ENV = "production"
    }
  }

  tags = {
    Name = "TripBookingFulfillment"
  }
}

# Lex Intent for Booking a Trip
resource "aws_lex_intent" "book_trip_intent" {
  name        = "BookTrip"
  description = "Intent to book a trip"

  sample_utterances = [
    "I want to book a trip",
    "Book a trip for me",
    "I need to travel"
  ]

  fulfillment_activity {
    type = "CodeHook"

    code_hook {
      message_version = "1.0"
      uri             = aws_lambda_function.fulfillment_function.arn
    }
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
        content      = "Where would you like to travel?"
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
    name             = "NumberOfTravelers"
    description      = "The number of travelers"
    slot_constraint  = "Required"
    slot_type        = "AMAZON.NUMBER"
    slot_type_version = "$$LATEST"
    priority         = 3

    value_elicitation_prompt {
      max_attempts = 3

      message {
        content      = "How many people are traveling?"
        content_type = "PlainText"
      }
    }
  }
}

# Lex Bot for Booking a Trip
resource "aws_lex_bot" "book_trip_bot" {
  name        = "BookTripBot"
  description = "Bot to help users book a trip"
  locale      = "en-US"
  voice_id    = "Joanna"
  child_directed = false

  abort_statement {
    message {
      content      = "Sorry, I am unable to assist with your request at this time."
      content_type = "PlainText"
    }
  }

  clarification_prompt {
    max_attempts = 3

    message {
      content      = "I didn't understand that. Can you please repeat?"
      content_type = "PlainText"
    }
  }

  intent {
    intent_name    = aws_lex_intent.book_trip_intent.name
    intent_version = "$$LATEST"
  }

  idle_session_ttl_in_seconds = 300
  process_behavior            = "BUILD"
}