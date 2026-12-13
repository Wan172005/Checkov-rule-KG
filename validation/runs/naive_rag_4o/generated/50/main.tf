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

resource "aws_iam_policy" "lex_bot_policy" {
  name        = "LexBotPolicy"
  description = "Policy for Lex bot to access AWS services"
  policy      = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "lambda:InvokeFunction"
      ],
      "Resource": "*"
    }
  ]
}
EOF
}

resource "aws_iam_role_policy_attachment" "lex_bot_policy_attachment" {
  role       = aws_iam_role.lex_bot_role.name
  policy_arn = aws_iam_policy.lex_bot_policy.arn
}

resource "aws_lambda_function" "pizza_order_handler" {
  function_name = "PizzaOrderHandler"
  runtime       = "nodejs14.x"
  role          = aws_iam_role.lex_bot_role.arn
  handler       = "index.handler"

  source_code_hash = filebase64sha256("lambda_function.zip")
  filename         = "lambda_function.zip"

  environment {
    variables = {
      LOG_LEVEL = "INFO"
    }
  }
}

resource "aws_lex_intent" "order_pizza_intent" {
  name        = "OrderPizzaIntent"
  description = "Intent for ordering pizzas"

  sample_utterances = [
    "I want to order a pizza",
    "Order a pizza",
    "Can I get a pizza?"
  ]

  fulfillment_activity {
    type = "CodeHook"
    code_hook {
      message_version = "1.0"
      uri             = aws_lambda_function.pizza_order_handler.arn
    }
  }

  prompt {
    max_attempts = 3
    message {
      content      = "What type of pizza would you like to order?"
      content_type = "PlainText"
    }
  }
}

resource "aws_lex_bot" "pizza_order_bot" {
  name        = "PizzaOrderBot"
  description = "Bot for ordering pizzas"
  locale      = "en-US"
  child_directed = false

  intent {
    intent_name    = aws_lex_intent.order_pizza_intent.name
    intent_version = "$LATEST"
  }

  clarification_prompt {
    max_attempts = 3
    message {
      content      = "I didn't understand that. Can you please repeat?"
      content_type = "PlainText"
    }
  }

  abort_statement {
    message {
      content      = "Sorry, I couldn't help you with your request."
      content_type = "PlainText"
    }
  }

  idle_session_ttl_in_seconds = 300
  role_arn                    = aws_iam_role.lex_bot_role.arn
}