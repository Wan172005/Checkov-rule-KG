provider "aws" {
  region = "us-east-1"
}

# Lambda function for code hook
resource "aws_iam_role" "lambda_execution_role" {
  name = "lambda_execution_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Effect    = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_policy" "lambda_policy" {
  name = "lambda_policy"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action   = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Effect   = "Allow"
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "lambda_policy_attachment" {
  role       = aws_iam_role.lambda_execution_role.name
  policy_arn = aws_iam_policy.lambda_policy.arn
}

resource "aws_lambda_function" "pizza_order_handler" {
  function_name = "pizza_order_handler"
  runtime       = "nodejs18.x"
  role          = aws_iam_role.lambda_execution_role.arn
  handler       = "index.handler"

  # Replace with your Lambda function code
  filename         = "lambda_function.zip"
  source_code_hash = filebase64sha256("lambda_function.zip")
}

# Lex Intent for ordering pizza
resource "aws_lex_intent" "order_pizza_intent" {
  name        = "OrderPizza"
  description = "Intent to order pizza"

  sample_utterances = [
    "I want to order a pizza",
    "Order a pizza for me",
    "Can I get a pizza?"
  ]

  slot {
    name             = "PizzaSize"
    description      = "Size of the pizza"
    slot_constraint  = "Required"
    slot_type        = "AMAZON.Food"
    priority         = 1
    sample_utterances = [
      "I want a {PizzaSize} pizza",
      "Make it a {PizzaSize} pizza"
    ]
    value_elicitation_prompt {
      max_attempts = 3
      message {
        content      = "What size pizza would you like? Small, Medium, or Large?"
        content_type = "PlainText"
      }
    }
  }

  slot {
    name             = "Toppings"
    description      = "Toppings for the pizza"
    slot_constraint  = "Optional"
    slot_type        = "AMAZON.Food"
    priority         = 2
    sample_utterances = [
      "Add {Toppings} to my pizza",
      "I want {Toppings} on my pizza"
    ]
    value_elicitation_prompt {
      max_attempts = 3
      message {
        content      = "What toppings would you like on your pizza?"
        content_type = "PlainText"
      }
    }
  }

  fulfillment_activity {
    type = "CodeHook"
    code_hook {
      message_version = "1.0"
      uri             = aws_lambda_function.pizza_order_handler.arn
    }
  }

  follow_up_prompt {
    prompt {
      max_attempts = 2
      message {
        content      = "Would you like to order drinks with your pizza?"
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

# Lex Bot for ordering pizza
resource "aws_lex_bot" "pizza_order_bot" {
  name        = "PizzaOrderBot"
  description = "Bot to order pizza for users"

  abort_statement {
    message {
      content      = "Sorry, I am unable to assist you at this time."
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

  child_directed              = false
  create_version              = false
  idle_session_ttl_in_seconds = 300
  locale                      = "en-US"
  process_behavior            = "BUILD"
  voice_id                    = "Joanna"

  intent {
    intent_name    = aws_lex_intent.order_pizza_intent.name
    intent_version = "1"
  }
}