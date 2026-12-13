provider "aws" {
  region = "us-east-1"
}

# Create an S3 bucket to store the Lambda function code
resource "aws_s3_bucket" "lambda_code_bucket" {
  bucket = "lambda-function-code-bucket"

  tags = {
    Name        = "LambdaCodeBucket"
    Environment = "Dev"
  }
}

# Upload the Lambda function code to the S3 bucket
resource "aws_s3_object" "lambda_code" {
  bucket = aws_s3_bucket.lambda_code_bucket.id
  key    = "lambda.js"
  source = "lambda.js" # Ensure this file exists locally
}

# IAM Role for Lambda Function
data "aws_iam_policy_document" "lambda_assume_role_policy" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "lambda_execution_role" {
  name               = "lambda_execution_role"
  assume_role_policy = data.aws_iam_policy_document.lambda_assume_role_policy.json

  tags = {
    Name = "LambdaExecutionRole"
  }
}

# Attach a policy to the IAM role to allow Lambda to log to CloudWatch
resource "aws_iam_role_policy_attachment" "lambda_logging_policy" {
  role       = aws_iam_role.lambda_execution_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

# Create the Lambda function
resource "aws_lambda_function" "lambda_function" {
  function_name = "my_lambda_function"
  runtime       = "nodejs18.x"
  handler       = "index.js"
  role          = aws_iam_role.lambda_execution_role.arn

  s3_bucket        = aws_s3_bucket.lambda_code_bucket.id
  s3_key           = aws_s3_object.lambda_code.key
  source_code_hash = filebase64sha256("lambda.js") # Ensure this file exists locally

  timeout = 10

  tags = {
    Name        = "MyLambdaFunction"
    Environment = "Dev"
  }
}

output "lambda_function_arn" {
  value = aws_lambda_function.lambda_function.arn
}