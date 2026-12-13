provider "aws" {
  region = "us-east-1"
}

# Create the S3 bucket for storing cat pictures
resource "aws_s3_bucket" "cat_pictures_bucket" {
  bucket = "cat-pictures-bucket"
  tags = {
    Name        = "Cat Pictures Bucket"
    Environment = "Production"
  }
}

# Create the DynamoDB table for storing cat data
resource "aws_dynamodb_table" "cat_table" {
  name           = "cat_table"
  billing_mode   = "PAY_PER_REQUEST"
  hash_key       = "name"

  attribute {
    name = "name"
    type = "S"
  }

  tags = {
    Name        = "Cat Table"
    Environment = "Production"
  }
}

# IAM Role for Lambda functions
data "aws_iam_policy_document" "lambda_assume_role_policy" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }

    actions = ["sts:AssumeRole"]
  }
}

resource "aws_iam_role" "lambda_execution_role" {
  name               = "lambda_execution_role"
  assume_role_policy = data.aws_iam_policy_document.lambda_assume_role_policy.json
}

resource "aws_iam_policy" "lambda_policy" {
  name        = "lambda_policy"
  description = "Policy for Lambda to access S3 and DynamoDB"
  policy      = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["s3:GetObject", "s3:PutObject"]
        Resource = ["${aws_s3_bucket.cat_pictures_bucket.arn}/*"]
      },
      {
        Effect   = "Allow"
        Action   = ["dynamodb:GetItem", "dynamodb:PutItem"]
        Resource = [aws_dynamodb_table.cat_table.arn]
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "lambda_policy_attachment" {
  role       = aws_iam_role.lambda_execution_role.name
  policy_arn = aws_iam_policy.lambda_policy.arn
}

# Lambda function for GET method
resource "aws_lambda_function" "get_cat_lambda" {
  function_name = "get_cat_lambda"
  runtime       = "nodejs18.x"
  handler       = "index.getCat"
  role          = aws_iam_role.lambda_execution_role.arn
  filename      = "get_cat_lambda.zip"

  environment {
    variables = {
      S3_BUCKET_NAME = aws_s3_bucket.cat_pictures_bucket.bucket
      DYNAMODB_TABLE = aws_dynamodb_table.cat_table.name
    }
  }
}

# Lambda function for PUT method
resource "aws_lambda_function" "put_cat_lambda" {
  function_name = "put_cat_lambda"
  runtime       = "nodejs18.x"
  handler       = "index.putCat"
  role          = aws_iam_role.lambda_execution_role.arn
  filename      = "put_cat_lambda.zip"

  environment {
    variables = {
      S3_BUCKET_NAME = aws_s3_bucket.cat_pictures_bucket.bucket
      DYNAMODB_TABLE = aws_dynamodb_table.cat_table.name
    }
  }
}

# API Gateway REST API
resource "aws_api_gateway_rest_api" "caas_api" {
  name        = "caas"
  description = "API for Cat as a Service"
}

# API Gateway Resource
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

# API Gateway Integration for GET
resource "aws_api_gateway_integration" "caas_get_integration" {
  rest_api_id          = aws_api_gateway_rest_api.caas_api.id
  resource_id          = aws_api_gateway_resource.caas_cat_resource.id
  http_method          = aws_api_gateway_method.caas_get_method.http_method
  type                 = "AWS_PROXY"
  integration_http_method = "POST"
  uri                  = aws_lambda_function.get_cat_lambda.invoke_arn
}

# API Gateway Integration for PUT
resource "aws_api_gateway_integration" "caas_put_integration" {
  rest_api_id          = aws_api_gateway_rest_api.caas_api.id
  resource_id          = aws_api_gateway_resource.caas_cat_resource.id
  http_method          = aws_api_gateway_method.caas_put_method.http_method
  type                 = "AWS_PROXY"
  integration_http_method = "POST"
  uri                  = aws_lambda_function.put_cat_lambda.invoke_arn
}