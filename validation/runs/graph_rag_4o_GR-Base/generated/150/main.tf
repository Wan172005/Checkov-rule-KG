provider "aws" {
  region = "us-east-1"
}

# IAM Role for Lambda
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

resource "aws_iam_role" "iam_for_lambda" {
  name               = "iam_for_example_lambda"
  assume_role_policy = data.aws_iam_policy_document.assume_role.json
}

resource "aws_iam_role_policy" "lambda_policy" {
  name   = "lambda_policy"
  role   = aws_iam_role.iam_for_lambda.id
  policy = jsonencode({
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

# Package Lambda Function Code
data "archive_file" "lambda" {
  type        = "zip"
  source_file = "lambda.js" # Ensure this file exists in your working directory
  output_path = "lambda_function_payload.zip"
}

# Lambda Function
resource "aws_lambda_function" "example_lambda" {
  filename         = "lambda_function_payload.zip"
  function_name    = "example_lambda"
  role             = aws_iam_role.iam_for_lambda.arn
  handler          = "index.handler"
  runtime          = "nodejs18.x"
  source_code_hash = data.archive_file.lambda.output_base64sha256

  environment {
    variables = {
      example_key = "example_value"
    }
  }
}

# Lambda Function URL
resource "aws_lambda_function_url" "example_lambda_url" {
  function_name = aws_lambda_function.example_lambda.function_name
  authorization_type = "NONE" # No authentication for simplicity; adjust as needed
}

# Output the Lambda Function URL
output "lambda_function_url" {
  value = aws_lambda_function_url.example_lambda_url.function_url
}