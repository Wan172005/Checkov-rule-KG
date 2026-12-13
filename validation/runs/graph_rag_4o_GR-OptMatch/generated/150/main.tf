provider "aws" {
  region = "us-east-1"
}

# IAM Role for Lambda Execution
resource "aws_iam_role" "lambda_execution_role" {
  name = "example_lambda_execution_role"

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
}

# IAM Policy for Lambda Execution Role
resource "aws_iam_role_policy" "lambda_execution_policy" {
  name   = "example_lambda_execution_policy"
  role   = aws_iam_role.lambda_execution_role.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Effect   = "Allow"
        Resource = "arn:aws:logs:*:*:*"
      }
    ]
  })
}

# Lambda Function
resource "aws_lambda_function" "example_lambda" {
  function_name = "example_lambda"
  runtime       = "python3.9"
  handler       = "lambda_function.lambda_handler"
  role          = aws_iam_role.lambda_execution_role.arn
  filename      = "example_lambda.zip" # Ensure this file exists in the same directory or provide the correct path.

  source_code_hash = filebase64sha256("example_lambda.zip")

  environment {
    variables = {
      ENV_VAR = "example_value"
    }
  }

  tags = {
    Name = "example_lambda"
  }
}

# Lambda Function URL
resource "aws_lambda_function_url" "example_lambda_url" {
  function_name = aws_lambda_function.example_lambda.function_name
  authorization_type = "NONE" # No authorization for simplicity. Use AWS_IAM for secured access.

  cors {
    allow_origins = ["*"]
    allow_methods = ["GET", "POST"]
  }
}

# Output the Lambda Function URL
output "lambda_function_url" {
  value = aws_lambda_function_url.example_lambda_url.function_url
}