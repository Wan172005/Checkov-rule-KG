provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_role" "lex_bot_role" {
  name = "LexBotRole"
  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Action    = "sts:AssumeRole",
        Effect    = "Allow",
        Principal = {
          Service = "lex.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy" "lex_bot_policy" {
  name   = "LexBotPolicy"
  role   = aws_iam_role.lex_bot_role.id
  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Action = [
          "lex:*",
          "cloudwatch:*",
          "logs:*",
          "s3:*"
        ],
        Effect   = "Allow",
        Resource = "*"
      }
    ]
  })
}

resource "aws_lex_bot" "example_bot" {
  name        = "ExampleBot"
  description = "A sample Lex bot with multiple slots"
  locale      = "en-US"
  child_directed = false

  intent {
    intent_name    = aws_lex_intent.order_food.name
    intent_version = aws_lex_intent.order_food.version
  }

  idle_session_ttl_in_seconds = 300
  role_arn                    = aws_iam_role.lex_bot_role.arn
}

resource "aws_lex_intent" "order_food" {
  name        = "OrderFoodIntent"
  description = "Intent to order food"

  slot {
    name            = "FoodItem"
    slot_constraint = "Required"
    slot_type       = "AMAZON.Food"
    priority        = 1
    sample_utterances = [
      "I want to order {FoodItem}",
      "Can I get {FoodItem}?"
    ]
    prompt {
      max_attempts = 3
      message {
        content      = "What food item would you like to order?"
        content_type = "PlainText"
      }
    }
  }

  slot {
    name            = "Quantity"
    slot_constraint = "Required"
    slot_type       = "AMAZON.Number"
    priority        = 2
    sample_utterances = [
      "I want {Quantity} of {FoodItem}",
      "Can I get {Quantity} {FoodItem}?"
    ]
    prompt {
      max_attempts = 3
      message {
        content      = "How many would you like to order?"
        content_type = "PlainText"
      }
    }
  }

  sample_utterances = [
    "I want to order food",
    "Can I place an order?"
  ]
}