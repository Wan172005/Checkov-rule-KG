provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_role" "lambda_role" {
  name               = "example_lambda_role"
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

resource "aws_lambda_function" "example_lambda" {
  function_name = "example_lambda"
  handler       = "index.handler"
  runtime       = "nodejs14.x"
  role          = aws_iam_role.lambda_role.arn
  source_code_hash = filebase64sha256("path/to/your/lambda/code.zip")

  environment {
    VARIABLE_NAME = "value"
  }
}

resource "aws_lambda_function_url" "example_lambda_url" {
  function_name = aws_lambda_function.example_lambda.function_name
  authorization_type = "NONE"
}