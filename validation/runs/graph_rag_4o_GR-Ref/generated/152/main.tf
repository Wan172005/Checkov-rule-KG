provider "aws" {
  region = "us-east-1"
}

# S3 Bucket to store Lambda deployment package
resource "aws_s3_bucket" "lambda_bucket" {
  bucket = "my-lambda-deployment-bucket"

  tags = {
    Name        = "LambdaDeploymentBucket"
    Environment = "Dev"
  }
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
      },
    ]
  })

  tags = {
    Name = "LambdaExecutionRole"
  }
}

# IAM Policy Attachment for Lambda Execution Role
resource "aws_iam_role_policy_attachment" "lambda_execution_policy" {
  role       = aws_iam_role.lambda_execution_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

# Lambda Function
resource "aws_lambda_function" "my_lambda_function" {
  function_name = "my_lambda_function"
  role          = aws_iam_role.lambda_execution_role.arn
  runtime       = "nodejs18.x"
  handler       = "index.handler"

  # S3 bucket and key for deployment package
  s3_bucket = aws_s3_bucket.lambda_bucket.id
  s3_key    = "lambda_function.zip"

  # Optional configurations
  memory_size = 128
  timeout     = 10

  tags = {
    Name = "MyLambdaFunction"
  }
}

# Lambda Function Alias
resource "aws_lambda_alias" "my_lambda_alias" {
  name             = "my_alias"
  description      = "Alias for version 1 of my Lambda function"
  function_name    = aws_lambda_function.my_lambda_function.arn
  function_version = "1"

  routing_config {
    additional_version_weights = {
      "2" = 0.5
    }
  }
}