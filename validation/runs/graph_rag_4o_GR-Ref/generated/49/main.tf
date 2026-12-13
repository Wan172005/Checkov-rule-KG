provider "aws" {
  region = "us-east-1"
}

# IAM Role for Lambda Function
data "aws_iam_policy_document" "lambda_assume_role" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }

    actions = ["sts:AssumeRole"]
  }
}

resource "aws_iam_role" "lambda_execution_role" {
  name               = "lambda_execution_role"
  assume_role_policy = data.aws_iam_policy_document.lambda_assume_role.json
}

resource "aws_iam_policy" "lambda_policy" {
  name        = "lambda_policy"
  description = "Policy for Lambda to access AWS services"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["logs:CreateLogGroup", "logs:CreateLogStream", "logs:PutLogEvents"]
        Resource = "arn:aws:logs:*:*:*"
      },
      {
        Effect   = "Allow"
        Action   = ["lex:PostText"]
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "lambda_policy_attachment" {
  role       = aws_iam_role.lambda_execution_role.name
  policy_arn = aws_iam_policy.lambda_policy.arn
}

# Lambda Function for Fulfillment
data "archive_file" "lambda_zip" {
  type        = "zip"
  source_file = "lambda_function.js" # Replace with your Lambda code file
  output_path = "lambda_function_payload.zip"
}

resource "aws_lambda_function" "pizza_order_fulfillment" {
  filename         = data.archive_file.lambda_zip.output_path
  function_name    = "pizza_order_fulfillment"
  role             = aws_iam_role.lambda_execution_role.arn
  handler          = "index.handler"
  runtime          = "nodejs18.x"
  source_code_hash = data.archive_file.lambda_zip.output_base64sha256

  environment {
    variables = {
      PIZZA_API_KEY = "example_api_key" # Example environment variable
    }
  }
}

# Lex Intent for Ordering Pizzas
resource "aws_lex_intent" "order_pizza_intent" {
  name           = "OrderPizza"
  description    = "Intent to order pizzas"
  create_version = true

  sample_utterances = [
    "I want to order a pizza",
    "Order {Quantity} {PizzaSize} pizzas",
    "I need a {PizzaSize} pizza"
  ]

  fulfillment_activity {
    type = "CodeHook"

    code_hook {
      message_version = "1.0"
      uri             = aws_lambda_function.pizza_order_fulfillment.arn
    }
  }

  slot {
    name            = "PizzaSize"
    description     = "Size of the pizza"
    slot_constraint = "Required"
    slot_type       = "AMAZON.Food"
    priority        = 1

    value_elicitation_prompt {
      max_attempts = 2

      message {
        content      = "What size pizza would you like?"
        content_type = "PlainText"
      }
    }
  }

  slot {
    name            = "Quantity"
    description     = "Number of pizzas"
    slot_constraint = "Required"
    slot_type       = "AMAZON.Number"
    priority        = 2

    value_elicitation_prompt {
      max_attempts = 2

      message {
        content      = "How many pizzas would you like to order?"
        content_type = "PlainText"
      }
    }
  }

  slot {
    name            = "DeliveryTime"
    description     = "Time for delivery"
    slot_constraint = "Optional"
    slot_type       = "AMAZON.TIME"
    priority        = 3

    value_elicitation_prompt {
      max_attempts = 2

      message {
        content      = "What time should we deliver your pizza?"
        content_type = "PlainText"
      }
    }
  }
}

# Lex Bot for Ordering Pizzas
resource "aws_lex_bot" "order_pizza_bot" {
  name                         = "OrderPizzaBot"
  description                  = "Bot to order pizzas"
  locale                       = "en-US"
  child_directed               = false
  enable_model_improvements    = true
  nlu_intent_confidence_threshold = 0.5
  idle_session_ttl_in_seconds  = 600
  process_behavior             = "BUILD"
  voice_id                     = "Joanna"
  create_version               = true

  abort_statement {
    message {
      content      = "Sorry, I couldn't process your request."
      content_type = "PlainText"
    }
  }

  clarification_prompt {
    max_attempts = 2

    message {
      content      = "I didn't understand that. Could you please repeat?"
      content_type = "PlainText"
    }
  }

  intent {
    intent_name    = aws_lex_intent.order_pizza_intent.name
    intent_version = aws_lex_intent.order_pizza_intent.version
  }
}