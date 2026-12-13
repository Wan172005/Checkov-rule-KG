# Provider Configuration
provider "aws" {
  region = "us-east-1"
}

# IAM Role for Lambda Execution
resource "aws_iam_role" "lambda_execution_role" {
  name = "example_lambda_execution_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Action = "sts:AssumeRole",
        Effect = "Allow",
        Principal = {
          Service = "lambda.amazonaws.com"
        }
      }
    ]
  })
}

# IAM Policy Attachment for CloudWatch Logs
resource "aws_iam_role_policy_attachment" "lambda_logs" {
  role       = aws_iam_role.lambda_execution_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

# Lambda Function
resource "aws_lambda_function" "example_lambda" {
  function_name = "example_lambda"
  runtime       = "python3.9"
  handler       = "lambda_function.lambda_handler"
  role          = aws_iam_role.lambda_execution_role.arn
  filename      = "example_lambda_payload.zip" # Ensure this file exists in the same directory as your Terraform configuration

  source_code_hash = filebase64sha256("example_lambda_payload.zip")

  environment {
    variables = {
      ENV_VAR = "example_value"
    }
  }
}

# Lambda Invocation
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