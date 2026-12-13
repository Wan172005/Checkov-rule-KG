provider "aws" {
  region = "us-east-1"
}

# IAM Role for Lex Bot to invoke Lambda
resource "aws_iam_role" "lex_lambda_role" {
  name = "lex_lambda_role"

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

# IAM Policy for Lambda invocation
resource "aws_iam_policy" "lex_lambda_policy" {
  name        = "lex_lambda_policy"
  description = "Policy for Lex to invoke Lambda function"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "lambda:InvokeFunction"
        ]
        Effect   = "Allow"
        Resource = aws_lambda_function.order_pizza_lambda.arn
      }
    ]
  })
}

# Attach Policy to Role
resource "aws_iam_role_policy_attachment" "lex_lambda_policy_attachment" {
  role       = aws_iam_role.lex_lambda_role.name
  policy_arn = aws_iam_policy.lex_lambda_policy.arn
}

# Lambda Function for Pizza Order Fulfillment
resource "aws_lambda_function" "order_pizza_lambda" {
  function_name = "order_pizza_lambda"
  runtime       = "nodejs14.x"
  role          = aws_iam_role.lex_lambda_role.arn
  handler       = "index.handler"

  # Example inline code for Lambda function
  source_code_hash = filebase64sha256("lambda.zip")
  filename         = "lambda.zip"

  environment {
    variables = {
      LOG_LEVEL = "INFO"
    }
  }
}

# Lex Intent for Ordering Pizza
resource "aws_lex_intent" "order_pizza_intent" {
  name           = "OrderPizza"
  description    = "Intent to order a pizza"
  create_version = false

  fulfillment_activity {
    type = "CodeHook"
  }

  sample_utterances = [
    "I want to order a pizza",
    "Order a pizza for me",
    "I would like to get a pizza",
  ]

  slot {
    name        = "PizzaType"
    description = "The type of pizza to order"
    priority    = 1

    slot_constraint   = "Required"
    slot_type         = "PizzaTypes"
    slot_type_version = "$$LATEST"

    value_elicitation_prompt {
      max_attempts = 2

      message {
        content      = "What type of pizza would you like to order?"
        content_type = "PlainText"
      }
    }
  }

  slot {
    name        = "PizzaSize"
    description = "The size of the pizza"
    priority    = 2

    slot_constraint   = "Required"
    slot_type         = "PizzaSizes"
    slot_type_version = "$$LATEST"

    value_elicitation_prompt {
      max_attempts = 2

      message {
        content      = "What size of pizza would you like?"
        content_type = "PlainText"
      }
    }
  }

  slot {
    name        = "DeliveryTime"
    description = "The time for pizza delivery"
    priority    = 3

    slot_constraint   = "Required"
    slot_type         = "AMAZON.TIME"
    slot_type_version = "$$LATEST"

    value_elicitation_prompt {
      max_attempts = 2

      message {
        content      = "At what time should the pizza be delivered?"
        content_type = "PlainText"
      }
    }
  }
}

# Lex Bot for Ordering Pizza
resource "aws_lex_bot" "order_pizza_bot" {
  name             = "OrderPizzaBot"
  description      = "Bot to order pizzas"
  child_directed   = false
  locale           = "en-US"
  process_behavior = "BUILD"
  create_version   = false

  idle_session_ttl_in_seconds = 600

  abort_statement {
    message {
      content      = "Sorry, I am not able to assist at this time."
      content_type = "PlainText"
    }
  }

  clarification_prompt {
    max_attempts = 2

    message {
      content      = "I didn't understand you, what would you like to do?"
      content_type = "PlainText"
    }
  }

  intent {
    intent_name    = aws_lex_intent.order_pizza_intent.name
    intent_version = "$LATEST"
  }
}