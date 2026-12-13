provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_role" "lambda_execution_role" {
  name = "example_lambda_execution_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Action    = "sts:AssumeRole",
        Effect    = "Allow",
        Principal = {
          Service = "lambda.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_policy" "lambda_logging_policy" {
  name        = "example_lambda_logging_policy"
  description = "Policy to allow Lambda function to log to CloudWatch"

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Action   = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ],
        Effect   = "Allow",
        Resource = "arn:aws:logs:*:*:*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "lambda_logging_attachment" {
  role       = aws_iam_role.lambda_execution_role.name
  policy_arn = aws_iam_policy.lambda_logging_policy.arn
}

resource "aws_lambda_function" "example_lambda" {
  function_name = "example_lambda"
  role          = aws_iam_role.lambda_execution_role.arn
  runtime       = "nodejs18.x"
  handler       = "index.handler"

  filename = "lambda_function.zip" # Ensure this file exists in the same directory as your Terraform configuration

  source_code_hash = filebase64sha256("lambda_function.zip")

  environment {
    variables = {
      EXAMPLE_VAR = "example_value"
    }
  }
}

resource "aws_lambda_invocation" "example_lambda_invocation" {
  function_name = aws_lambda_function.example_lambda.function_name
  input         = jsonencode({
    key1 = "value1",
    key2 = "value2"
  })
}

output "lambda_invocation_result" {
  value = aws_lambda_invocation.example_lambda_invocation.result
}