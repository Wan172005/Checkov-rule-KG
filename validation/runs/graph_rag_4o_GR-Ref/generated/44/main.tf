provider "aws" {
  region = "us-east-1"
}

# IAM Role for Lambda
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

resource "aws_iam_role_policy" "lambda_policy" {
  name   = "lambda_policy"
  role   = aws_iam_role.lambda_execution_role.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action   = ["logs:CreateLogGroup", "logs:CreateLogStream", "logs:PutLogEvents"]
        Effect   = "Allow"
        Resource = "arn:aws:logs:*:*:*"
      },
      {
        Action   = ["lex:PostText"]
        Effect   = "Allow"
        Resource = "*"
      }
    ]
  })
}

# Lambda Function
data "archive_file" "lambda_zip" {
  type        = "zip"
  source_file = "lambda_function.js" # Replace with your Lambda function file
  output_path = "lambda_function_payload.zip"
}

resource "aws_lambda_function" "pizza_order_function" {
  filename         = data.archive_file.lambda_zip.output_path
  function_name    = "pizza_order_function"
  role             = aws_iam_role.lambda_execution_role.arn
  handler          = "index.handler"
  runtime          = "nodejs18.x"
  source_code_hash = data.archive_file.lambda_zip.output_base64sha256

  environment {
    variables = {
      PIZZA_API_URL = "https://example.com/api" # Example environment variable
    }
  }
}

# Lex Intent
resource "aws_lex_intent" "order_pizza_intent" {
  name           = "OrderPizza"
  description    = "Intent to order a pizza"
  create_version = true

  sample_utterances = [
    "I want to order a pizza",
    "Order a {PizzaSize} {PizzaType} pizza",
    "I want {Quantity} {PizzaSize} pizzas"
  ]

  slot {
    name             = "PizzaSize"
    description      = "Size of the pizza"
    slot_constraint  = "Required"
    slot_type        = "AMAZON.Food"
    slot_type_version = "$LATEST"

    value_elicitation_prompt {
      max_attempts = 2
      message {
        content      = "What size pizza would you like? Small, Medium, or Large?"
        content_type = "PlainText"
      }
    }
  }

  slot {
    name             = "PizzaType"
    description      = "Type of the pizza"
    slot_constraint  = "Required"
    slot_type        = "AMAZON.Food"
    slot_type_version = "$LATEST"

    value_elicitation_prompt {
      max_attempts = 2
      message {
        content      = "What type of pizza would you like? For example, Pepperoni or Margherita."
        content_type = "PlainText"
      }
    }
  }

  slot {
    name             = "Quantity"
    description      = "Number of pizzas"
    slot_constraint  = "Required"
    slot_type        = "AMAZON.Number"
    slot_type_version = "$LATEST"

    value_elicitation_prompt {
      max_attempts = 2
      message {
        content      = "How many pizzas would you like to order?"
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

  follow_up_prompt {
    prompt {
      max_attempts = 2
      message {
        content      = "Would you like to order a drink with your pizza?"
        content_type = "PlainText"
      }
    }

    rejection_statement {
      message {
        content      = "Okay, no drinks will be added to your order."
        content_type = "PlainText"
      }
    }
  }
}

# Lex Bot
resource "aws_lex_bot" "pizza_order_bot" {
  name             = "PizzaOrderBot"
  description      = "Bot to order pizza"
  locale           = "en-US"
  child_directed   = false
  create_version   = true
  process_behavior = "BUILD"

  abort_statement {
    message {
      content      = "Sorry, I am unable to process your request at this time."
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
    intent_name    = aws_lex_intent.order_pizza_intent.name
    intent_version = aws_lex_intent.order_pizza_intent.version
  }

  idle_session_ttl_in_seconds = 300
  voice_id                    = "Joanna"
}