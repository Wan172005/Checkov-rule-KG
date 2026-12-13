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
}

# Lambda Function for Fulfillment
resource "aws_lambda_function" "pizza_order_fulfillment" {
  filename         = "lambda_function_payload.zip" # Ensure this file exists in your working directory
  function_name    = "PizzaOrderFulfillment"
  role             = aws_iam_role.lambda_execution_role.arn
  handler          = "index.handler"
  runtime          = "nodejs18.x"
  source_code_hash = filebase64sha256("lambda_function_payload.zip")

  environment {
    variables = {
      PIZZA_API_KEY = "example_api_key"
    }
  }
}

# Lex Intent for Ordering Pizza
resource "aws_lex_intent" "order_pizza_intent" {
  name           = "OrderPizza"
  description    = "Intent to order a pizza"
  create_version = true

  sample_utterances = [
    "I want to order a pizza",
    "Can I get a pizza?",
    "Order a pizza for me",
  ]

  fulfillment_activity {
    type = "CodeHook"

    code_hook {
      message_version = "1.0"
      uri             = aws_lambda_function.pizza_order_fulfillment.arn
    }
  }

  slot {
    name              = "PizzaType"
    description       = "Type of pizza to order"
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
    name              = "PizzaSize"
    description       = "Size of the pizza"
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
    name              = "DeliveryTime"
    description       = "Time for pizza delivery"
    slot_constraint   = "Required"
    slot_type         = "AMAZON.TIME"
    slot_type_version = "$$LATEST"

    value_elicitation_prompt {
      max_attempts = 2

      message {
        content      = "What time should we deliver your pizza?"
        content_type = "PlainText"
      }
    }
  }
}

# Lex Bot for Ordering Pizza
resource "aws_lex_bot" "order_pizza_bot" {
  name             = "OrderPizzaBot"
  description      = "Bot to order pizzas for kids"
  child_directed   = true
  locale           = "en-US"
  process_behavior = "BUILD"
  create_version   = true
  idle_session_ttl_in_seconds = 300

  abort_statement {
    message {
      content      = "Sorry, I am unable to assist with your pizza order right now."
      content_type = "PlainText"
    }
  }

  clarification_prompt {
    max_attempts = 2

    message {
      content      = "I didn't understand that. Can you please clarify?"
      content_type = "PlainText"
    }
  }

  intent {
    intent_name    = aws_lex_intent.order_pizza_intent.name
    intent_version = aws_lex_intent.order_pizza_intent.version
  }
}