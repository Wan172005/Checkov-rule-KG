provider "aws" {
  region = "us-east-1"
}

# IAM Role for Lambda Execution
data "aws_iam_policy_document" "lambda_assume_role_policy" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }

    effect = "Allow"
  }
}

resource "aws_iam_role" "lambda_execution_role" {
  name               = "lambda_execution_role"
  assume_role_policy = data.aws_iam_policy_document.lambda_assume_role_policy.json

  tags = {
    Name = "LambdaExecutionRole"
  }
}

resource "aws_iam_role_policy_attachment" "lambda_basic_execution" {
  role       = aws_iam_role.lambda_execution_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

# Lambda Function
resource "aws_lambda_function" "example" {
  function_name = "example_lambda_function"
  runtime       = "nodejs18.x"
  handler       = "lambda.handler"
  role          = aws_iam_role.lambda_execution_role.arn
  filename      = "lambda.zip" # Ensure lambda.js is zipped into lambda.zip

  memory_size = 128
  timeout     = 10

  tags = {
    Environment = "Dev"
    Name        = "ExampleLambdaFunction"
  }
}