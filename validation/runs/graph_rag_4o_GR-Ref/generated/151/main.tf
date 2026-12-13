provider "aws" {
  region = "us-east-1"
}

# Create an S3 bucket to store the Lambda function code
resource "aws_s3_bucket" "lambda_bucket" {
  bucket = "example-lambda-bucket"
  acl    = "private"

  tags = {
    Name        = "LambdaBucket"
    Environment = "Dev"
  }
}

# Upload the Lambda function code to the S3 bucket
resource "aws_s3_object" "lambda_code" {
  bucket = aws_s3_bucket.lambda_bucket.id
  key    = "example_lambda.zip"
  source = "example_lambda.zip" # Ensure this file exists locally
}

# Create an IAM role for the Lambda function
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
  name               = "example_lambda_execution_role"
  assume_role_policy = data.aws_iam_policy_document.lambda_assume_role_policy.json

  tags = {
    Name = "LambdaExecutionRole"
  }
}

resource "aws_iam_role_policy_attachment" "lambda_execution_policy" {
  role       = aws_iam_role.lambda_execution_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

# Create the Lambda function
resource "aws_lambda_function" "example_lambda" {
  function_name = "example_lambda"
  role          = aws_iam_role.lambda_execution_role.arn
  handler       = "index.handler"
  runtime       = "nodejs18.x"
  s3_bucket     = aws_s3_bucket.lambda_bucket.id
  s3_key        = aws_s3_object.lambda_code.key

  tags = {
    Name = "ExampleLambdaFunction"
  }
}

# Invoke the Lambda function
resource "aws_lambda_invocation" "invoke_example_lambda" {
  function_name = aws_lambda_function.example_lambda.function_name

  input = jsonencode({
    key1 = "value1"
    key2 = "value2"
  })
}

output "lambda_invocation_result" {
  value = jsondecode(aws_lambda_invocation.invoke_example_lambda.result)["key1"]
}