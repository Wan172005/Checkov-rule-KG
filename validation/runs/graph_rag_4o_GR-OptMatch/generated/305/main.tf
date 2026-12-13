provider "aws" {
  region = "us-east-1"
}

# S3 Bucket for storing cat pictures
resource "aws_s3_bucket" "cat_pictures_bucket" {
  bucket = "cat-pictures-bucket"
}

# DynamoDB Table for storing cat information
resource "aws_dynamodb_table" "cat_table" {
  name           = "cat_table"
  billing_mode   = "PAY_PER_REQUEST"
  hash_key       = "name"

  attribute {
    name = "name"
    type = "S"
  }
}

# IAM Role for Lambda Functions
resource "aws_iam_role" "lambda_role" {
  name = "lambda_execution_role"

  assume_role_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Action": "sts:AssumeRole",
      "Effect": "Allow",
      "Principal": {
        "Service": "lambda.amazonaws.com"
      }
    }
  ]
}
EOF
}

# IAM Policy for Lambda Functions
resource "aws_iam_policy" "lambda_policy" {
  name        = "lambda_access_policy"
  description = "Policy for Lambda to access S3 and DynamoDB"

  policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "s3:GetObject",
        "s3:PutObject"
      ],
      "Resource": "arn:aws:s3:::cat-pictures-bucket/*"
    },
    {
      "Effect": "Allow",
      "Action": [
        "dynamodb:GetItem",
        "dynamodb:PutItem"
      ],
      "Resource": "arn:aws:dynamodb:us-east-1:*:table/cat_table"
    }
  ]
}
EOF
}

# Attach IAM Policy to IAM Role
resource "aws_iam_role_policy_attachment" "lambda_policy_attachment" {
  role       = aws_iam_role.lambda_role.name
  policy_arn = aws_iam_policy.lambda_policy.arn
}

# Lambda Function for GET Method
resource "aws_lambda_function" "get_cat_lambda" {
  function_name = "get_cat_lambda"
  role          = aws_iam_role.lambda_role.arn
  handler       = "index.handler"
  runtime       = "nodejs14.x"
  source_code_hash = filebase64sha256("get_cat.zip")
  filename      = "get_cat.zip"
}

# Lambda Function for PUT Method
resource "aws_lambda_function" "put_cat_lambda" {
  function_name = "put_cat_lambda"
  role          = aws_iam_role.lambda_role.arn
  handler       = "index.handler"
  runtime       = "nodejs14.x"
  source_code_hash = filebase64sha256("put_cat.zip")
  filename      = "put_cat.zip"
}

# API Gateway REST API
resource "aws_api_gateway_rest_api" "caas_api" {
  name        = "caas"
  description = "API for managing cat data"
}

# API Gateway Resource for "cat" endpoint
resource "aws_api_gateway_resource" "caas_cat_resource" {
  rest_api_id = aws_api_gateway_rest_api.caas_api.id
  parent_id   = aws_api_gateway_rest_api.caas_api.root_resource_id
  path_part   = "cat"
}

# API Gateway Method for GET
resource "aws_api_gateway_method" "caas_get_method" {
  rest_api_id   = aws_api_gateway_rest_api.caas_api.id
  resource_id   = aws_api_gateway_resource.caas_cat_resource.id
  http_method   = "GET"
  authorization = "NONE"
}

# API Gateway Method for PUT
resource "aws_api_gateway_method" "caas_put_method" {
  rest_api_id   = aws_api_gateway_rest_api.caas_api.id
  resource_id   = aws_api_gateway_resource.caas_cat_resource.id
  http_method   = "PUT"
  authorization = "NONE"
}

# API Gateway Integration for GET Method
resource "aws_api_gateway_integration" "caas_get_integration" {
  rest_api_id          = aws_api_gateway_rest_api.caas_api.id
  resource_id          = aws_api_gateway_resource.caas_cat_resource.id
  http_method          = aws_api_gateway_method.caas_get_method.http_method
  type                 = "AWS_PROXY"
  integration_http_method = "POST"
  uri                  = aws_lambda_function.get_cat_lambda.invoke_arn
}

# API Gateway Integration for PUT Method
resource "aws_api_gateway_integration" "caas_put_integration" {
  rest_api_id          = aws_api_gateway_rest_api.caas_api.id
  resource_id          = aws_api_gateway_resource.caas_cat_resource.id
  http_method          = aws_api_gateway_method.caas_put_method.http_method
  type                 = "AWS_PROXY"
  integration_http_method = "POST"
  uri                  = aws_lambda_function.put_cat_lambda.invoke_arn
}

# Permissions for API Gateway to invoke Lambda Functions
resource "aws_lambda_permission" "get_cat_permission" {
  statement_id  = "AllowExecutionFromAPIGateway"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.get_cat_lambda.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_api_gateway_rest_api.caas_api.execution_arn}/*/*"
}

resource "aws_lambda_permission" "put_cat_permission" {
  statement_id  = "AllowExecutionFromAPIGateway"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.put_cat_lambda.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_api_gateway_rest_api.caas_api.execution_arn}/*/*"
}