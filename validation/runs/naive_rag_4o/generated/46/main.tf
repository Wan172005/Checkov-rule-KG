provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_role" "lex_bot_role" {
  name               = "LexBotRole"
  assume_role_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Service": "lex.amazonaws.com"
      },
      "Action": "sts:AssumeRole"
    }
  ]
}
EOF
}

resource "aws_iam_role_policy" "lex_bot_policy" {
  name   = "LexBotPolicy"
  role   = aws_iam_role.lex_bot_role.id
  policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "lex:*",
        "cloudwatch:*",
        "logs:*"
      ],
      "Resource": "*"
    }
  ]
}
EOF
}

resource "aws_lex_bot" "trip_booking_bot" {
  name                        = "TripBookingBot"
  locale                      = "en-US"
  idle_session_ttl_in_seconds = 300
  enable_model_improvements   = true

  intent {
    intent_name    = "BookTripIntent"
    intent_version = "1"
  }

  intent {
    intent_name    = "GetTravelerDetailsIntent"
    intent_version = "1"
  }

  intent {
    intent_name    = "GetTravelDatesIntent"
    intent_version = "1"
  }

  prompt {
    max_attempts = 3

    message {
      content      = "Where would you like to travel?"
      content_type = "PlainText"
    }

    message {
      content      = "Please specify your destination."
      content_type = "PlainText"
    }
  }

  prompt {
    max_attempts = 3

    message {
      content      = "What dates are you planning to travel?"
      content_type = "PlainText"
    }

    message {
      content      = "Please provide your travel dates."
      content_type = "PlainText"
    }
  }

  prompt {
    max_attempts = 3

    message {
      content      = "How many travelers will be joining you?"
      content_type = "PlainText"
    }

    message {
      content      = "Please specify the number of travelers."
      content_type = "PlainText"
    }
  }

  role_arn = aws_iam_role.lex_bot_role.arn
}