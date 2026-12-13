# Configure the AWS provider
provider "aws" {
  region = "us-east-1"
}

# Create an IAM role for the Lambda function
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
}

# Attach a policy to the IAM role for basic Lambda execution
resource "aws_iam_policy_attachment" "lambda_execution_policy" {
  name       = "lambda_execution_policy_attachment"
  roles      = [aws_iam_role.lambda_execution_role.name]
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

# Create the Lambda function
resource "aws_lambda_function" "lambda_function" {
  function_name = "my_lambda_function"
  runtime       = "nodejs18.x"
  handler       = "lambda.handler"
  filename      = "lambda.js" # Ensure this file is in the same directory as the Terraform configuration
  role          = aws_iam_role.lambda_execution_role.arn
  timeout       = 10

  # Optional description
  description = "A Lambda function to run the lambda.js file"
}