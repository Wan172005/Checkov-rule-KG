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

resource "aws_iam_role" "lambda_role" {
  name               = "lambda_execution_role"
  assume_role_policy = data.aws_iam_policy_document.lambda_assume_role.json
}

resource "aws_iam_policy" "lambda_policy" {
  name        = "lambda_policy"
  description = "Policy for Lambda to interact with AWS services"
  policy      = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["logs:CreateLogGroup", "logs:CreateLogStream", "logs:PutLogEvents"]
        Resource = "arn:aws:logs:*:*:*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "lambda_policy_attachment" {
  role       = aws_iam_role.lambda_role.name
  policy_arn = aws_iam_policy.lambda_policy.arn
}

# Lambda Function for Fulfillment
data "archive_file" "lambda_zip" {
  type        = "zip"
  source_file = "lambda_function.js" # Replace with your Lambda function file
  output_path = "lambda_function_payload.zip"
}

resource "aws_lambda_function" "pizza_fulfillment" {
  filename         = data.archive_file.lambda_zip.output_path
  function_name    = "pizza_fulfillment_function"
  role             = aws_iam_role.lambda_role.arn
  handler          = "index.handler"
  runtime          = "nodejs18.x"
  source_code_hash = data.archive_file.lambda_zip.output_base64sha256

  environment {
    variables = {
      ENV = "production"
    }
  }
}

# Intents for the Pizza Bot
resource "aws_lex_intent" "choose_pizza_type" {
  name           = "ChoosePizzaType"
  description    = "Intent to choose the type of pizza"
  create_version = true

  sample_utterances = [
    "I want a {PizzaType} pizza",
    "Can I get a {PizzaType} pizza?",
    "Order a {PizzaType} pizza"
  ]

  slot {
    name             = "PizzaType"
    description      = "Type of pizza to order"
    slot_constraint  = "Required"
    slot_type        = "AMAZON.Food"
    slot_type_version = "$LATEST"

    value_elicitation_prompt {
      max_attempts = 3
      message {
        content      = "What type of pizza would you like to order?"
        content_type = "PlainText"
      }
    }
  }

  fulfillment_activity {
    type = "CodeHook"

    code_hook {
      message_version = "1.0"
      uri             = aws_lambda_function.pizza_fulfillment.arn
    }
  }
}

resource "aws_lex_intent" "choose_pizza_size" {
  name           = "ChoosePizzaSize"
  description    = "Intent to choose the size of the pizza"
  create_version = true

  sample_utterances = [
    "I want a {PizzaSize} pizza",
    "Can I get a {PizzaSize} pizza?",
    "Order a {PizzaSize} pizza"
  ]

  slot {
    name             = "PizzaSize"
    description      = "Size of the pizza to order"
    slot_constraint  = "Required"
    slot_type        = "AMAZON.Food"
    slot_type_version = "$LATEST"

    value_elicitation_prompt {
      max_attempts = 3
      message {
        content      = "What size of pizza would you like to order?"
        content_type = "PlainText"
      }
    }
  }

  fulfillment_activity {
    type = "CodeHook"

    code_hook {
      message_version = "1.0"
      uri             = aws_lambda_function.pizza_fulfillment.arn
    }
  }
}

# Additional intents can be defined similarly for:
# - Confirming the order
# - Adding toppings
# - Canceling the order

# Amazon Lex Bot
resource "aws_lex_bot" "pizza_ordering_bot" {
  name           = "PizzaOrderingBot"
  description    = "Bot for ordering pizzas"
  create_version = true

  intents {
    intent_name    = aws_lex_intent.choose_pizza_type.name
    intent_version = aws_lex_intent.choose_pizza_type.version
  }

  intents {
    intent_name    = aws_lex_intent.choose_pizza_size.name
    intent_version = aws_lex_intent.choose_pizza_size.version
  }

  # Add other intents here

  child_directed = false
  locale         = "en-US"
  voice_id       = "Joanna"
}