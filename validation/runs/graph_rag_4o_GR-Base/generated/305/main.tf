provider "aws" {
  region = "us-east-1"
}

# S3 Bucket to store cat pictures
resource "aws_s3_bucket" "cat_pictures" {
  bucket = "cat-pictures-bucket"
}

# DynamoDB Table to store cat information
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
  name        = "lambda_policy"
  description = "Policy for Lambda to access S3, DynamoDB, and API Gateway"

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
        "dynamodb:PutItem",
        "dynamodb:GetItem"
      ],
      "Resource": "arn:aws:dynamodb:us-east-1:*:table/cat_table"
    },
    {
      "Effect": "Allow",
      "Action": [
        "apigateway:*"
      ],
      "Resource": "*"
    }
  ]
}
EOF
}

# Attach Policy to IAM Role
resource "aws_iam_role_policy_attachment" "lambda_policy_attachment" {
  role       = aws_iam_role.lambda_role.name
  policy_arn = aws_iam_policy.lambda_policy.arn
}

# Lambda Function for GET Method
resource "aws_lambda_function" "caas_get" {
  function_name = "caas_get"
  role          = aws_iam_role.lambda_role.arn
  handler       = "index.handler"
  runtime       = "nodejs14.x"
  source_code_hash = filebase64sha256("lambda_get.zip")
  filename      = "lambda_get.zip"
  environment {
    variables = {
      S3_BUCKET = aws_s3_bucket.cat_pictures.bucket
      DYNAMODB_TABLE = aws_dynamodb_table.cat_table.name
    }
  }
}

# Lambda Function for PUT Method
resource "aws_lambda_function" "caas_put" {
  function_name = "caas_put"
  role          = aws_iam_role.lambda_role.arn
  handler       = "index.handler"
  runtime       = "nodejs14.x"
  source_code_hash = filebase64sha256("lambda_put.zip")
  filename      = "lambda_put.zip"
  environment {
    variables = {
      S3_BUCKET = aws_s3_bucket.cat_pictures.bucket
      DYNAMODB_TABLE = aws_dynamodb_table.cat_table.name
    }
  }
}

# API Gateway Rest API
resource "aws_api_gateway_rest_api" "caas" {
  name        = "caas"
  description = "API Gateway for Cat as a Service"
}

# API Gateway Resource
resource "aws_api_gateway_resource" "caas_cat" {
  rest_api_id = aws_api_gateway_rest_api.caas.id
  parent_id   = aws_api_gateway_rest_api.caas.root_resource_id
  path_part   = "cat"
}

# API Gateway Method for GET
resource "aws_api_gateway_method" "caas_get" {
  rest_api_id   = aws_api_gateway_rest_api.caas.id
  resource_id   = aws_api_gateway_resource.caas_cat.id
  http_method   = "GET"
  authorization = "NONE"
}

# API Gateway Integration for GET
resource "aws_api_gateway_integration" "caas_get_integration" {
  rest_api_id   = aws_api_gateway_rest_api.caas.id
  resource_id   = aws_api_gateway_resource.caas_cat.id
  http_method   = aws_api_gateway_method.caas_get.http_method
  type          = "AWS_PROXY"
  uri           = aws_lambda_function.caas_get.invoke_arn
}

# API Gateway Method for PUT
resource "aws_api_gateway_method" "caas_put" {
  rest_api_id   = aws_api_gateway_rest_api.caas.id
  resource_id   = aws_api_gateway_resource.caas_cat.id
  http_method   = "PUT"
  authorization = "NONE"
}

# API Gateway Integration for PUT
resource "aws_api_gateway_integration" "caas_put_integration" {
  rest_api_id   = aws_api_gateway_rest_api.caas.id
  resource_id   = aws_api_gateway_resource.caas_cat.id
  http_method   = aws_api_gateway_method.caas_put.http_method
  type          = "AWS_PROXY"
  uri           = aws_lambda_function.caas_put.invoke_arn
}

# Grant API Gateway permission to invoke Lambda functions
resource "aws_lambda_permission" "allow_api_gateway_get" {
  statement_id  = "AllowExecutionFromAPIGateway"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.caas_get.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_api_gateway_rest_api.caas.execution_arn}/*/*"
}

resource "aws_lambda_permission" "allow_api_gateway_put" {
  statement_id  = "AllowExecutionFromAPIGateway"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.caas_put.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_api_gateway_rest_api.caas.execution_arn}/*/*"
}