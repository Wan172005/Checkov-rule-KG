provider "aws" {
  region = "us-east-1"
}

# S3 Bucket to store cat pictures
resource "aws_s3_bucket" "cat_pictures" {
  bucket = "cat-pictures-bucket-unique-id"
  acl    = "private"

  tags = {
    Name = "CatPicturesBucket"
  }
}

# DynamoDB Table to store metadata about cat pictures
resource "aws_dynamodb_table" "cat_metadata" {
  name           = "CatPicturesMetadata"
  billing_mode   = "PAY_PER_REQUEST"
  hash_key       = "id"
  attribute {
    name = "id"
    type = "S"
  }

  tags = {
    Name = "CatPicturesMetadataTable"
  }
}

# IAM Role for Lambda Function
data "aws_iam_policy_document" "lambda_assume_role" {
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
  assume_role_policy = data.aws_iam_policy_document.lambda_assume_role.json

  inline_policy {
    name = "lambda-s3-dynamodb-policy"
    policy = jsonencode({
      Version = "2012-10-17"
      Statement = [
        {
          Effect   = "Allow"
          Action   = ["s3:*"]
          Resource = [
            aws_s3_bucket.cat_pictures.arn,
            "${aws_s3_bucket.cat_pictures.arn}/*"
          ]
        },
        {
          Effect   = "Allow"
          Action   = ["dynamodb:*"]
          Resource = aws_dynamodb_table.cat_metadata.arn
        },
        {
          Effect   = "Allow"
          Action   = ["logs:*"]
          Resource = "arn:aws:logs:*:*:*"
        }
      ]
    })
  }
}

# Lambda Function to handle uploads and random retrievals
resource "aws_lambda_function" "cat_service" {
  function_name = "CatServiceFunction"
  runtime       = "python3.9"
  handler       = "lambda_function.lambda_handler"
  role          = aws_iam_role.lambda_execution_role.arn
  timeout       = 10

  # Replace with the path to your deployment package
  filename         = "cat_service.zip"
  source_code_hash = filebase64sha256("cat_service.zip")

  environment {
    variables = {
      S3_BUCKET = aws_s3_bucket.cat_pictures.bucket
      TABLE_NAME = aws_dynamodb_table.cat_metadata.name
    }
  }
}

# API Gateway REST API
resource "aws_api_gateway_rest_api" "cat_api" {
  name        = "CatServiceAPI"
  description = "API for uploading and retrieving cat pictures"
}

# API Gateway Resource for /upload
resource "aws_api_gateway_resource" "upload_resource" {
  rest_api_id = aws_api_gateway_rest_api.cat_api.id
  parent_id   = aws_api_gateway_rest_api.cat_api.root_resource_id
  path_part   = "upload"
}

# API Gateway Resource for /random
resource "aws_api_gateway_resource" "random_resource" {
  rest_api_id = aws_api_gateway_rest_api.cat_api.id
  parent_id   = aws_api_gateway_rest_api.cat_api.root_resource_id
  path_part   = "random"
}

# API Gateway Method for POST /upload
resource "aws_api_gateway_method" "upload_method" {
  rest_api_id   = aws_api_gateway_rest_api.cat_api.id
  resource_id   = aws_api_gateway_resource.upload_resource.id
  http_method   = "POST"
  authorization = "NONE"
}

# API Gateway Method for GET /random
resource "aws_api_gateway_method" "random_method" {
  rest_api_id   = aws_api_gateway_rest_api.cat_api.id
  resource_id   = aws_api_gateway_resource.random_resource.id
  http_method   = "GET"
  authorization = "NONE"
}

# API Gateway Integration for POST /upload
resource "aws_api_gateway_integration" "upload_integration" {
  rest_api_id = aws_api_gateway_rest_api.cat_api.id
  resource_id = aws_api_gateway_resource.upload_resource.id
  http_method = aws_api_gateway_method.upload_method.http_method
  type        = "AWS_PROXY"
  integration_http_method = "POST"
  uri         = aws_lambda_function.cat_service.invoke_arn
}

# API Gateway Integration for GET /random
resource "aws_api_gateway_integration" "random_integration" {
  rest_api_id = aws_api_gateway_rest_api.cat_api.id
  resource_id = aws_api_gateway_resource.random_resource.id
  http_method = aws_api_gateway_method.random_method.http_method
  type        = "AWS_PROXY"
  integration_http_method = "POST"
  uri         = aws_lambda_function.cat_service.invoke_arn
}

# Lambda Permission for API Gateway to invoke the function
resource "aws_lambda_permission" "api_gateway_permission" {
  statement_id  = "AllowAPIGatewayInvoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.cat_service.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_api_gateway_rest_api.cat_api.execution_arn}/*/*"
}

# Deploy API Gateway
resource "aws_api_gateway_deployment" "cat_api_deployment" {
  rest_api_id = aws_api_gateway_rest_api.cat_api.id
  depends_on = [
    aws_api_gateway_integration.upload_integration,
    aws_api_gateway_integration.random_integration
  ]
}

# API Gateway Stage
resource "aws_api_gateway_stage" "cat_api_stage" {
  rest_api_id = aws_api_gateway_rest_api.cat_api.id
  deployment_id = aws_api_gateway_deployment.cat_api_deployment.id
  stage_name = "prod"
}