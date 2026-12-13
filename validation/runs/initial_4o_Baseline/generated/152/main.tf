provider "aws" {
  region = "us-west-2"
}

resource "aws_iam_role" "lambda_role" {
  name               = "lambda_exec_role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Principal = {
        Service = "lambda.amazonaws.com"
      }
      Effect    = "Allow"
      Sid       = "
    }]
  })
}

resource "aws_lambda_function" "my_lambda" {
  function_name = "my_lambda_function"
  role          = aws_iam_role.lambda_role.arn
  handler       = "index.handler"
  runtime       = "nodejs14.x"
  filename      = "function.zip"

  source_code_hash = filebase64sha256("function.zip")

  environment {
    var1 = "value1"
  }
}

resource "aws_lambda_alias" "my_lambda_alias" {
  name             = "my_lambda_alias"
  function_name    = aws_lambda_function.my_lambda.function_name
  function_version = aws_lambda_function.my_lambda.version
}