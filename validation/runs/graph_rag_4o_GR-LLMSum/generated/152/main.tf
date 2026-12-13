provider "aws" {
  region = "us-east-1"
}

# IAM Role for Lambda Execution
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
      }
    ]
  })

  # Attach the AWSLambdaBasicExecutionRole policy
  managed_policy_arns = [
    "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
  ]
}

# Lambda Function
resource "aws_lambda_function" "example_lambda" {
  function_name = "example_lambda_function"
  runtime       = "python3.9"
  handler       = "lambda_function.lambda_handler"
  role          = aws_iam_role.lambda_execution_role.arn
  filename      = "example_lambda.zip" # Ensure this file exists in the working directory
  publish       = true # Publish a version of the Lambda function
}

# Lambda Alias
resource "aws_lambda_alias" "example_alias" {
  name             = "example_alias"
  description      = "Alias for example Lambda function"
  function_name    = aws_lambda_function.example_lambda.function_name
  function_version = aws_lambda_function.example_lambda.version
}