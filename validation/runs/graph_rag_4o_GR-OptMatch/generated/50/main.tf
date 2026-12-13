provider "aws" {
  region = "us-east-1"
}

# IAM Role for Lambda Function
resource "aws_iam_role" "lambda_role" {
  name = "lex_lambda_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Sid    = ""
        Principal = {
          Service = "lambda.amazonaws.com"
        }
      },
    ]
  })
}

# IAM Policy for Lambda Function
resource "aws_iam_policy" "lambda_policy" {
  name        = "lex_lambda_policy"
  description = "Policy for Lambda to interact with Lex"
  policy      = jsonencode({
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
      {
        Action = [
          "lex:PostText",
          "lex:PostContent"
        ]
        Effect   = "Allow"
        Resource = "*"
      }
    ]
  })
}

# Attach Policy to Role
resource "aws_iam_role_policy_attachment" "lambda_policy_attachment" {
  role       = aws_iam_role.lambda_role.name
  policy_arn = aws_iam_policy.lambda_policy.arn
}

# Lambda Function
resource "aws_lambda_function" "pizza_order_function" {
  filename         = "lambda_function.zip" # Ensure this file is uploaded to the working directory
  function_name    = "PizzaOrderFunction"
  role             = aws_iam_role.lambda_role.arn
  handler          = "index.handler"
  runtime          = "nodejs14.x"
  source_code_hash = filebase64sha256("lambda_function.zip")

  environment {
    variables = {
      LOG_LEVEL = "INFO"
    }
  }
}

# Lex Intent for Ordering Pizza
resource "aws_lex_intent" "order_pizza_intent" {
  name        = "OrderPizza"
  description = "Intent to order a pizza"

  sample_utterances = [
    "I want to order a pizza",
    "Order a pizza for me",
    "Can I get a pizza?"
  ]

  slot {
    name             = "PizzaType"
    description      = "Type of pizza to order"
    slot_constraint  = "Required"
    slot_type        = "AMAZON.Food"
    slot_type_version = "$LATEST"

    value_elicitation_prompt {
      max_attempts = 2
      message {
        content      = "What type of pizza would you like to order?"
        content_type = "PlainText"
      }
    }
  }

  slot {
    name             = "PizzaSize"
    description      = "Size of the pizza"
    slot_constraint  = "Required"
    slot_type        = "AMAZON.Food"
    slot_type_version = "$LATEST"

    value_elicitation_prompt {
      max_attempts = 2
      message {
        content      = "What size of pizza would you like?"
        content_type = "PlainText"
      }
    }
  }

  slot {
    name             = "DeliveryTime"
    description      = "Time for pizza delivery"
    slot_constraint  = "Required"
    slot_type        = "AMAZON.TIME"
    slot_type_version = "$LATEST"

    value_elicitation_prompt {
      max_attempts = 2
      message {
        content      = "What time should we deliver your pizza?"
        content_type = "PlainText"
      }
    }
  }

  fulfillment_activity {
    type = "CodeHook"

    code_hook {
      message_version = "1.0"
      uri             = aws_lambda_function.pizza_order_function.arn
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

  abort_statement {
    message {
      content      = "Sorry, I couldn't process your request. Please try again later."
      content_type = "PlainText"
    }
  }

  intent {
    intent_name    = aws_lex_intent.order_pizza_intent.name
    intent_version = "$LATEST"
  }

  idle_session_ttl_in_seconds = 300
}