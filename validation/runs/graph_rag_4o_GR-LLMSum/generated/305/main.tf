provider "aws" {
  region = "us-east-1"
}

# S3 Bucket for storing cat pictures
resource "aws_s3_bucket" "cat_pictures" {
  bucket = "cat-pictures-bucket"
  acl    = "private"

  tags = {
    Name        = "CatPicturesBucket"
    Environment = "Production"
  }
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

  tags = {
    Name        = "CatTable"
    Environment = "Production"
  }
}

# IAM Role for Lambda Functions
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

# IAM Policy for Lambda Functions
resource "aws_iam_policy" "lambda_policy" {
  name        = "lambda_policy"
  description = "Policy for Lambda to access S3 and DynamoDB"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "s3:GetObject",
          "s3:PutObject"
        ]
        Effect   = "Allow"
        Resource = "${aws_s3_bucket.cat_pictures.arn}/*"
      },
      {
        Action = [
          "dynamodb:GetItem",
          "dynamodb:PutItem"
        ]
        Effect   = "Allow"
        Resource = aws_dynamodb_table.cat_table.arn
      }
    ]
  })
}

# Attach IAM Policy to Role
resource "aws_iam_role_policy_attachment" "lambda_policy_attachment" {
  role       = aws_iam_role.lambda_execution_role.name
  policy_arn = aws_iam_policy.lambda_policy.arn
}

# Lambda Function for GET Method
resource "aws_lambda_function" "caas_get_lambda" {
  function_name = "caas_get_lambda"
  runtime       = "python3.9"
  handler       = "lambda_function.lambda_handler"
  role          = aws_iam_role.lambda_execution_role.arn
  filename      = "caas_get_lambda.zip"

  environment {
    variables = {
      S3_BUCKET = aws_s3_bucket.cat_pictures.bucket
      TABLE_NAME = aws_dynamodb_table.cat_table.name
    }
  }
}

# Lambda Function for PUT Method
resource "aws_lambda_function" "caas_put_lambda" {
  function_name = "caas_put_lambda"
  runtime       = "python3.9"
  handler       = "lambda_function.lambda_handler"
  role          = aws_iam_role.lambda_execution_role.arn
  filename      = "caas_put_lambda.zip"

  environment {
    variables = {
      S3_BUCKET = aws_s3_bucket.cat_pictures.bucket
      TABLE_NAME = aws_dynamodb_table.cat_table.name
    }
  }
}

# API Gateway REST API
resource "aws_api_gateway_rest_api" "caas" {
  name        = "caas"
  description = "Cat as a Service API"
}

# API Gateway Resource for "cat"
resource "aws_api_gateway_resource" "caas_cat" {
  rest_api_id = aws_api_gateway_rest_api.caas.id
  parent_id   = aws_api_gateway_rest_api.caas.root_resource_id
  path_part   = "cat"
}

# GET Method for "cat" Resource
resource "aws_api_gateway_method" "caas_get" {
  rest_api_id   = aws_api_gateway_rest_api.caas.id
  resource_id   = aws_api_gateway_resource.caas_cat.id
  http_method   = "GET"
  authorization = "NONE"
}

# PUT Method for "cat" Resource
resource "aws_api_gateway_method" "caas_put" {
  rest_api_id   = aws_api_gateway_rest_api.caas.id
  resource_id   = aws_api_gateway_resource.caas_cat.id
  http_method   = "PUT"
  authorization = "NONE"
}

# Integration for GET Method
resource "aws_api_gateway_integration" "caas_get_integration" {
  rest_api_id          = aws_api_gateway_rest_api.caas.id
  resource_id          = aws_api_gateway_resource.caas_cat.id
  http_method          = aws_api_gateway_method.caas_get.http_method
  type                 = "AWS_PROXY"
  integration_http_method = "POST"
  uri                  = aws_lambda_function.caas_get_lambda.invoke_arn
}

# Integration for PUT Method
resource "aws_api_gateway_integration" "caas_put_integration" {
  rest_api_id          = aws_api_gateway_rest_api.caas.id
  resource_id          = aws_api_gateway_resource.caas_cat.id
  http_method          = aws_api_gateway_method.caas_put.http_method
  type                 = "AWS_PROXY"
  integration_http_method = "POST"
  uri                  = aws_lambda_function.caas_put_lambda.invoke_arn
}

# Lambda Permission for GET Method
resource "aws_lambda_permission" "caas_get_permission" {
  statement_id  = "AllowExecutionFromAPIGateway"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.caas_get_lambda.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_api_gateway_rest_api.caas.execution_arn}/*/*"
}

# Lambda Permission for PUT Method
resource "aws_lambda_permission" "caas_put_permission" {
  statement_id  = "AllowExecutionFromAPIGateway"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.caas_put_lambda.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_api_gateway_rest_api.caas.execution_arn}/*/*"
}