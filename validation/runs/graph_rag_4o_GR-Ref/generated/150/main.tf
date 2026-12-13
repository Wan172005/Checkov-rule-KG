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
  name               = "example_lambda_execution_role"
  assume_role_policy = data.aws_iam_policy_document.lambda_assume_role_policy.json

  tags = {
    Name = "LambdaExecutionRole"
  }
}

resource "aws_iam_role_policy_attachment" "lambda_basic_execution" {
  role       = aws_iam_role.lambda_execution_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

# S3 Bucket for Lambda Deployment Package
resource "aws_s3_bucket" "lambda_bucket" {
  bucket = "example-lambda-deployment-bucket"

  tags = {
    Name        = "LambdaDeploymentBucket"
    Environment = "Dev"
  }
}

# Lambda Function Deployment Package
resource "aws_s3_bucket_object" "lambda_deployment_package" {
  bucket = aws_s3_bucket.lambda_bucket.id
  key    = "example_lambda.zip"
  source = "path/to/your/example_lambda.zip" # Replace with the actual path to your deployment package
}

# Lambda Function
resource "aws_lambda_function" "example_lambda" {
  function_name = "example_lambda"
  role          = aws_iam_role.lambda_execution_role.arn
  runtime       = "python3.9" # Replace with your runtime
  handler       = "lambda_function.lambda_handler" # Replace with your handler
  s3_bucket     = aws_s3_bucket.lambda_bucket.id
  s3_key        = aws_s3_bucket_object.lambda_deployment_package.key

  tags = {
    Name = "ExampleLambdaFunction"
  }
}

# Lambda Function URL
resource "aws_lambda_function_url" "example_lambda_url" {
  function_name = aws_lambda_function.example_lambda.function_name
  authorization_type = "NONE" # Public access; adjust as needed

  cors {
    allow_origins = ["*"]
    allow_methods = ["GET", "POST"]
  }
}

output "lambda_function_url" {
  value = aws_lambda_function_url.example_lambda_url.function_url
}