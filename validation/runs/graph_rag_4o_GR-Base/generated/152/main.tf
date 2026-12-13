provider "aws" {
  region = "us-east-1"
}

# IAM Role for Lambda Function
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

# Archive the Lambda function code
data "archive_file" "lambda_code" {
  type        = "zip"
  source_file = "lambda.js" # Ensure this file exists in your working directory
  output_path = "lambda_function_payload.zip"
}

# Create the Lambda Function
resource "aws_lambda_function" "my_lambda_function" {
  filename         = "lambda_function_payload.zip"
  function_name    = "my_lambda_function"
  role             = aws_iam_role.lambda_execution_role.arn
  handler          = "index.handler"
  runtime          = "nodejs18.x"
  source_code_hash = data.archive_file.lambda_code.output_base64sha256

  environment {
    variables = {
      example_key = "example_value"
    }
  }
}

# Create an Alias for the Lambda Function
resource "aws_lambda_alias" "my_lambda_alias" {
  name             = "my_alias"
  function_name    = aws_lambda_function.my_lambda_function.function_name
  function_version = "1" # Points to the first published version of the Lambda function
}