provider "aws" {
  region = "us-east-1"
}

# IAM Role for Lambda Execution
data "aws_iam_policy_document" "assume_role" {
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
  assume_role_policy = data.aws_iam_policy_document.assume_role.json
}

resource "aws_iam_policy" "lambda_policy" {
  name        = "lambda_policy"
  description = "Policy for Lambda execution"
  policy      = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = "arn:aws:logs:*:*:*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "lambda_policy_attachment" {
  role       = aws_iam_role.lambda_execution_role.name
  policy_arn = aws_iam_policy.lambda_policy.arn
}

# Archive the Lambda Function Code
data "archive_file" "lambda" {
  type        = "zip"
  source_file = "lambda.js" # Ensure this file exists in your working directory
  output_path = "lambda_function_payload.zip"
}

# Create the Lambda Function
resource "aws_lambda_function" "example_lambda" {
  filename      = "lambda_function_payload.zip"
  function_name = "example_lambda"
  role          = aws_iam_role.lambda_execution_role.arn
  handler       = "index.handler" # Ensure the handler matches your code structure

  source_code_hash = data.archive_file.lambda.output_base64sha256

  runtime = "nodejs18.x"

  environment {
    variables = {
      foo = "bar"
    }
  }
}

# Invoke the Lambda Function
resource "aws_lambda_invocation" "invoke_example_lambda" {
  function_name = aws_lambda_function.example_lambda.function_name

  input = jsonencode({
    key1 = "value1"
    key2 = "value2"
  })
}

# Output the result of the Lambda invocation
output "lambda_invocation_result" {
  value = jsondecode(aws_lambda_invocation.invoke_example_lambda.result)["key1"]
}