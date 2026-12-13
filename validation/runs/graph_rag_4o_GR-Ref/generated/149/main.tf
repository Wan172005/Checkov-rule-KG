provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

# IAM Policy Document for Lambda Execution Role
data "aws_iam_policy_document" "lambda_assume_role_policy" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }

    actions = ["sts:AssumeRole"]
  }
}

# IAM Role for Lambda Function
resource "aws_iam_role" "lambda_execution_role" {
  name               = "lambda_execution_role"
  assume_role_policy = data.aws_iam_policy_document.lambda_assume_role_policy.json
}

# Archive the Lambda Function Code
data "archive_file" "lambda_package" {
  type        = "zip"
  source_file = "lambda.js" # Path to the source file
  output_path = "lambda_function_payload.zip"
}

# Lambda Function
resource "aws_lambda_function" "my_lambda_function" {
  function_name = "my_lambda_function"
  runtime       = "nodejs18.x"
  handler       = "index.handler" # Specify the handler
  role          = aws_iam_role.lambda_execution_role.arn
  filename      = data.archive_file.lambda_package.output_path

  # Optional: Environment variables (if needed)
  environment {
    variables = {
      ENV_VAR = "value"
    }
  }

  # Optional: Tags for the Lambda function
  tags = {
    Name        = "MyLambdaFunction"
    Environment = "Dev"
  }
}