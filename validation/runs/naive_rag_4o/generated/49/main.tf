provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_role" "lambda_execution_role" {
  name               = "lambda_execution_role"
  assume_role_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Action": "sts:AssumeRole",
      "Effect": "Allow",
      "Principal": {
        "Service": "lambda.amazonaws.com"
      }
    }
  ]
}
EOF
}

resource "aws_iam_policy" "lambda_policy" {
  name        = "lambda_policy"
  description = "Policy for Lambda function to interact with AWS services"
  policy      = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "logs:CreateLogGroup",
        "logs:CreateLogStream",
        "logs:PutLogEvents"
      ],
      "Resource": "*"
    }
  ]
}
EOF
}

resource "aws_iam_role_policy_attachment" "lambda_policy_attachment" {
  role       = aws_iam_role.lambda_execution_role.name
  policy_arn = aws_iam_policy.lambda_policy.arn
}

resource "aws_lambda_function" "order_pizza_lambda" {
  function_name = "OrderPizzaLambda"
  role          = aws_iam_role.lambda_execution_role.arn
  handler       = "index.handler"
  runtime       = "nodejs14.x"
  source_code_hash = filebase64sha256("lambda.zip")
  filename      = "lambda.zip"
}

resource "aws_lex_intent" "order_pizza_intent" {
  name = "OrderPizzaIntent"

  sample_utterances = [
    "I want a {PizzaSize} pizza",
    "Order {Quantity} {PizzaSize} pizzas",
    "Can I get a {PizzaSize} pizza?"
  ]

  fulfillment_activity {
    type = "CodeHook"
    code_hook {
      message_version = "1.0"
      uri             = aws_lambda_function.order_pizza_lambda.arn
    }
  }
}

resource "aws_lex_bot" "order_pizza_bot" {
  name                        = "OrderPizzaBot"
  locale                      = "en-US"
  child_directed              = false
  enable_model_improvements   = true
  nlu_intent_confidence_threshold = 0.5
  idle_session_ttl_in_seconds = 300

  intent {
    intent_name = aws_lex_intent.order_pizza_intent.name
    intent_version = "$LATEST"
  }
}