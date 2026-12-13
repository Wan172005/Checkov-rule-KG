provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_role" "lex_bot_role" {
  name               = "lex_bot_role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Principal = {
          Service = "lex.amazonaws.com"
        }
        Effect    = "Allow"
        Sid       = "
      },
    ]
  })
}

resource "aws_iam_policy" "lex_bot_policy" {
  name        = "lex_bot_policy"
  description = "IAM Policy for Lex bot to access necessary services"
  
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action   = [
          "polly:SynthesizeSpeech",
          "lambda:InvokeFunction",
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Effect   = "Allow"
        Resource = "*"
      },
    ]
  })
}

resource "aws_iam_role_policy_attachment" "attach_lex_bot_policy" {
  policy_arn = aws_iam_policy.lex_bot_policy.arn
  role       = aws_iam_role.lex_bot_role.name
}

resource "aws_lex_bot" "trip_booking_bot" {
  name                = "TripBookingBot"
  description         = "A bot to book trips"
  
  voice_id            = "Joanna" 
  locale              = "en-US"
  mode                = "TEXT"
  
  clarification_prompt {
    messages = [
      {
        content     = "Could you please repeat that?",
        content_type = "PlainText"
      },
    ]
    max_attempts = 2
  }

  abort_statement {
    messages = [
      {
        content     = "I'm sorry, I couldn't understand you. Please try again.",
        content_type = "PlainText"
      },
    ]
  }

  intent {
    name = "BookTripIntent"
    samples = [
      "I want to book a trip to {Destination}",
      "Help me book a trip to {Destination}",
    ]

    slots {
      name     = "Destination"
      slot_type = "AMAZON.Location"
    }

    fulfillment_activity {
      type = "ReturnIntent"
    }
  }

  status = "READY"
  iam_role_arn = aws_iam_role.lex_bot_role.arn
}