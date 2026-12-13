provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_role" "lambda_execution_role" {
  name               = "lambda_execution_role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Principal = {
        Service = "lambda.amazonaws.com"
      }
      Effect = "Allow"
      Sid    = "
    }]
  })
}

resource "aws_iam_policy" "lambda_policy" {
  name   = "lambda_policy"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = [
        "logs:CreateLogGroup",
        "logs:CreateLogStream",
        "logs:PutLogEvents"
      ]
      Resource = "*"
      Effect = "Allow"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "attach_policy" {
  policy_arn = aws_iam_policy.lambda_policy.arn
  role       = aws_iam_role.lambda_execution_role.name
}

resource "aws_lambda_function" "pizza_ordering_function" {
  function_name = "PizzaOrderingFunction"
  role          = aws_iam_role.lambda_execution_role.arn
  handler       = "index.handler"
  runtime       = "nodejs14.x"

  source_code_hash = filebase64sha256("lambda.zip")

  environment {
    VAR1 = "value1"
  }
}

resource "aws_lex_bot" "pizza_ordering_bot" {
  name                = "PizzaOrderingBot"
  locale              = "en-US"
  child_directed      = false
  process_behavior    = "BUILD"
  clarification_prompt {
    max_attempts = 2
    messages = [{
      content   = "I'm sorry, could you please repeat that?"
      content_type = "PlainText"
    }]
  }

  abort_statement {
    messages = [{
      content   = "Sorry, I couldn't understand. Please try again."
      content_type = "PlainText"
    }]
  }

  intent {
    name     = "OrderPizzaIntent"
    fulfillment_activity {
      type = "CodeHook"
      code_hook {
        message_version = "1.0"
        uri             = aws_lambda_function.pizza_ordering_function.invoke_arn
        lambda_code_hook {
          payload_format_version = "1.0"
        }
      }
    }
    slots {
      name     = "PizzaType"
      slot_type = "AMAZON.Food"
      prompt {
        messages = [{
          content   = "What type of pizza would you like to order?"
          content_type = "PlainText"
        }]
        max_attempts = 2
      }
    }
    sample_utterances = [
      "I'd like to order a pizza",
      "Can I get a pizza?",
      "Order a pizza for me"
    ]
  }
}