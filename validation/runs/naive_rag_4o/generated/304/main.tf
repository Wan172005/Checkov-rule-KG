provider "aws" {
  region = "us-east-1"
}

# S3 Bucket for storing cat pictures
resource "aws_s3_bucket" "cat_pictures" {
  bucket = "cat-pictures-bucket"
  acl    = "private"
}

# DynamoDB Table for storing metadata
resource "aws_dynamodb_table" "cat_metadata" {
  name           = "CatMetadata"
  billing_mode   = "PAY_PER_REQUEST"
  hash_key       = "id"

  attribute {
    name = "id"
    type = "S"
  }
}

# IAM Role for Lambda Functions
resource "aws_iam_role" "lambda_role" {
  name = "lambda_execution_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Effect    = "Allow"
        Principal = { Service = "lambda.amazonaws.com" }
      }
    ]
  })
}

# IAM Policy for Lambda Functions
resource "aws_iam_policy" "lambda_policy" {
  name = "lambda_policy"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action   = ["s3:PutObject", "s3:GetObject", "s3:ListBucket"]
        Effect   = "Allow"
        Resource = [
          aws_s3_bucket.cat_pictures.arn,
          "${aws_s3_bucket.cat_pictures.arn}/*"
        ]
      },
      {
        Action   = ["dynamodb:PutItem", "dynamodb:Scan"]
        Effect   = "Allow"
        Resource = aws_dynamodb_table.cat_metadata.arn
      },
      {
        Action   = ["logs:CreateLogGroup", "logs:CreateLogStream", "logs:PutLogEvents"]
        Effect   = "Allow"
        Resource = "arn:aws:logs:*:*:*"
      }
    ]
  })
}

# Attach Policy to Role
resource "aws_iam_role_policy_attachment" "lambda_policy_attachment" {
  role       = aws_iam_role.lambda_role.name
  policy_arn = aws_iam_policy.lambda_policy.arn
}

# Lambda Function for Uploading Cat Pictures
resource "aws_lambda_function" "upload_function" {
  function_name = "uploadCatPicture"
  runtime       = "python3.9"
  handler       = "upload.handler"
  role          = aws_iam_role.lambda_role.arn

  filename = "upload_function.zip" # Ensure this file is uploaded to the working directory

  environment {
    variables = {
      S3_BUCKET = aws_s3_bucket.cat_pictures.bucket
      TABLE_NAME = aws_dynamodb_table.cat_metadata.name
    }
  }
}

# Lambda Function for Retrieving Random Cat Pictures
resource "aws_lambda_function" "retrieve_function" {
  function_name = "retrieveCatPicture"
  runtime       = "python3.9"
  handler       = "retrieve.handler"
  role          = aws_iam_role.lambda_role.arn

  filename = "retrieve_function.zip" # Ensure this file is uploaded to the working directory

  environment {
    variables = {
      S3_BUCKET = aws_s3_bucket.cat_pictures.bucket
      TABLE_NAME = aws_dynamodb_table.cat_metadata.name
    }
  }
}

# API Gateway REST API
resource "aws_api_gateway_rest_api" "cat_api" {
  name = "CatAPI"
}

# API Gateway Resource for Upload
resource "aws_api_gateway_resource" "upload_resource" {
  rest_api_id = aws_api_gateway_rest_api.cat_api.id
  parent_id   = aws_api_gateway_rest_api.cat_api.root_resource_id
  path_part   = "upload"
}

# API Gateway Resource for Retrieve
resource "aws_api_gateway_resource" "retrieve_resource" {
  rest_api_id = aws_api_gateway_rest_api.cat_api.id
  parent_id   = aws_api_gateway_rest_api.cat_api.root_resource_id
  path_part   = "retrieve"
}

# API Gateway Method for Upload
resource "aws_api_gateway_method" "upload_method" {
  rest_api_id   = aws_api_gateway_rest_api.cat_api.id
  resource_id   = aws_api_gateway_resource.upload_resource.id
  http_method   = "POST"
  authorization = "NONE"
}

# API Gateway Method for Retrieve
resource "aws_api_gateway_method" "retrieve_method" {
  rest_api_id   = aws_api_gateway_rest_api.cat_api.id
  resource_id   = aws_api_gateway_resource.retrieve_resource.id
  http_method   = "GET"
  authorization = "NONE"
}

# API Gateway Integration for Upload
resource "aws_api_gateway_integration" "upload_integration" {
  rest_api_id = aws_api_gateway_rest_api.cat_api.id
  resource_id = aws_api_gateway_resource.upload_resource.id
  http_method = aws_api_gateway_method.upload_method.http_method
  type        = "AWS_PROXY"
  integration_http_method = "POST"
  uri         = aws_lambda_function.upload_function.invoke_arn
}

# API Gateway Integration for Retrieve
resource "aws_api_gateway_integration" "retrieve_integration" {
  rest_api_id = aws_api_gateway_rest_api.cat_api.id
  resource_id = aws_api_gateway_resource.retrieve_resource.id
  http_method = aws_api_gateway_method.retrieve_method.http_method
  type        = "AWS_PROXY"
  integration_http_method = "POST"
  uri         = aws_lambda_function.retrieve_function.invoke_arn
}

# Lambda Permission for API Gateway to Invoke Upload Function
resource "aws_lambda_permission" "upload_permission" {
  statement_id  = "AllowAPIGatewayInvokeUpload"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.upload_function.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_api_gateway_rest_api.cat_api.execution_arn}/*/POST/upload"
}

# Lambda Permission for API Gateway to Invoke Retrieve Function
resource "aws_lambda_permission" "retrieve_permission" {
  statement_id  = "AllowAPIGatewayInvokeRetrieve"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.retrieve_function.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_api_gateway_rest_api.cat_api.execution_arn}/*/GET/retrieve"
}

# Deploy API Gateway
resource "aws_api_gateway_deployment" "cat_api_deployment" {
  rest_api_id = aws_api_gateway_rest_api.cat_api.id
  stage_name  = "prod"
}