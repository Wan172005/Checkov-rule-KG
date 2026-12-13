provider "aws" {
  region = "us-east-1"
}

# S3 Bucket to store cat pictures
resource "aws_s3_bucket" "cat_pictures" {
  bucket = "cat-pictures-bucket"

  tags = {
    Name        = "CatPicturesBucket"
    Environment = "Production"
  }
}

# IAM Role for Lambda Function
resource "aws_iam_role" "lambda_role" {
  name = "lambda-s3-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Action    = "sts:AssumeRole",
        Effect    = "Allow",
        Principal = {
          Service = "lambda.amazonaws.com"
        }
      }
    ]
  })
}

# IAM Policy for Lambda to access S3
resource "aws_iam_policy" "lambda_s3_policy" {
  name        = "lambda-s3-policy"
  description = "Policy for Lambda to access S3 bucket"

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Action   = [
          "s3:PutObject",
          "s3:GetObject",
          "s3:ListBucket"
        ],
        Effect   = "Allow",
        Resource = [
          aws_s3_bucket.cat_pictures.arn,
          "${aws_s3_bucket.cat_pictures.arn}/*"
        ]
      }
    ]
  })
}

# Attach IAM Policy to IAM Role
resource "aws_iam_role_policy_attachment" "lambda_s3_attachment" {
  role       = aws_iam_role.lambda_role.name
  policy_arn = aws_iam_policy.lambda_s3_policy.arn
}

# Lambda Function to handle uploads and random retrievals
resource "aws_lambda_function" "cat_pictures_handler" {
  function_name = "cat-pictures-handler"
  role          = aws_iam_role.lambda_role.arn
  runtime       = "python3.9"
  handler       = "lambda_function.lambda_handler"

  # Path to the Lambda function code
  filename = "lambda_function.zip"

  environment {
    variables = {
      BUCKET_NAME = aws_s3_bucket.cat_pictures.bucket
    }
  }

  tags = {
    Name        = "CatPicturesHandler"
    Environment = "Production"
  }
}

# API Gateway REST API
resource "aws_api_gateway_rest_api" "cat_pictures_api" {
  name        = "CatPicturesAPI"
  description = "API for uploading and retrieving cat pictures"
}

# API Gateway Resource for upload endpoint
resource "aws_api_gateway_resource" "upload_resource" {
  rest_api_id = aws_api_gateway_rest_api.cat_pictures_api.id
  parent_id   = aws_api_gateway_rest_api.cat_pictures_api.root_resource_id
  path_part   = "upload"
}

# API Gateway Resource for retrieve endpoint
resource "aws_api_gateway_resource" "retrieve_resource" {
  rest_api_id = aws_api_gateway_rest_api.cat_pictures_api.id
  parent_id   = aws_api_gateway_rest_api.cat_pictures_api.root_resource_id
  path_part   = "retrieve"
}

# API Gateway Method for upload endpoint
resource "aws_api_gateway_method" "upload_method" {
  rest_api_id   = aws_api_gateway_rest_api.cat_pictures_api.id
  resource_id   = aws_api_gateway_resource.upload_resource.id
  http_method   = "POST"
  authorization = "NONE"
}

# API Gateway Method for retrieve endpoint
resource "aws_api_gateway_method" "retrieve_method" {
  rest_api_id   = aws_api_gateway_rest_api.cat_pictures_api.id
  resource_id   = aws_api_gateway_resource.retrieve_resource.id
  http_method   = "GET"
  authorization = "NONE"
}

# API Gateway Integration for upload endpoint
resource "aws_api_gateway_integration" "upload_integration" {
  rest_api_id = aws_api_gateway_rest_api.cat_pictures_api.id
  resource_id = aws_api_gateway_resource.upload_resource.id
  http_method = aws_api_gateway_method.upload_method.http_method
  type        = "AWS_PROXY"
  uri         = aws_lambda_function.cat_pictures_handler.invoke_arn
}

# API Gateway Integration for retrieve endpoint
resource "aws_api_gateway_integration" "retrieve_integration" {
  rest_api_id = aws_api_gateway_rest_api.cat_pictures_api.id
  resource_id = aws_api_gateway_resource.retrieve_resource.id
  http_method = aws_api_gateway_method.retrieve_method.http_method
  type        = "AWS_PROXY"
  uri         = aws_lambda_function.cat_pictures_handler.invoke_arn
}

# Lambda Permission for API Gateway to invoke the function
resource "aws_lambda_permission" "api_gateway_permission" {
  statement_id  = "AllowExecutionFromAPIGateway"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.cat_pictures_handler.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_api_gateway_rest_api.cat_pictures_api.execution_arn}/*/*"
}

# Deploy API Gateway
resource "aws_api_gateway_deployment" "cat_pictures_deployment" {
  rest_api_id = aws_api_gateway_rest_api.cat_pictures_api.id
  depends_on = [
    aws_api_gateway_integration.upload_integration,
    aws_api_gateway_integration.retrieve_integration
  ]
}

output "api_endpoint" {
  value = aws_api_gateway_deployment.cat_pictures_deployment.invoke_url
}