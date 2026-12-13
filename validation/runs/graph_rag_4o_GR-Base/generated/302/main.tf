provider "aws" {
  region = "us-east-1"
}

# Create an S3 bucket to store cat pictures
resource "aws_s3_bucket" "cat_pictures_bucket" {
  bucket = "cat-pictures-bucket"

  tags = {
    Name        = "Cat Pictures Bucket"
    Environment = "Production"
  }
}

# Define the IAM role for the Lambda function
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

resource "aws_iam_role" "lambda_role" {
  name               = "lambda_cat_pictures_role"
  assume_role_policy = data.aws_iam_policy_document.lambda_assume_role.json
}

# Attach policies to the Lambda role for S3 access
resource "aws_iam_policy" "lambda_s3_policy" {
  name        = "lambda_s3_access_policy"
  description = "Policy for Lambda to access S3 bucket"
  policy      = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["s3:PutObject", "s3:GetObject", "s3:ListBucket"],
        Resource = [
          aws_s3_bucket.cat_pictures_bucket.arn,
          "${aws_s3_bucket.cat_pictures_bucket.arn}/*"
        ]
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "lambda_s3_policy_attachment" {
  role       = aws_iam_role.lambda_role.name
  policy_arn = aws_iam_policy.lambda_s3_policy.arn
}

# Create the Lambda function
resource "aws_lambda_function" "cat_pictures_handler" {
  filename         = "lambda.zip" # Ensure this zip file contains your Lambda code
  function_name    = "cat_pictures_handler"
  role             = aws_iam_role.lambda_role.arn
  handler          = "index.handler"
  runtime          = "nodejs20.x"
  source_code_hash = filebase64sha256("lambda.zip")

  environment {
    variables = {
      BUCKET_NAME = aws_s3_bucket.cat_pictures_bucket.bucket
    }
  }
}

# Create an API Gateway REST API
resource "aws_api_gateway_rest_api" "cat_pictures_api" {
  name        = "CatPicturesAPI"
  description = "API for uploading and retrieving cat pictures"
}

# Create a resource for the upload endpoint
resource "aws_api_gateway_resource" "upload_resource" {
  rest_api_id = aws_api_gateway_rest_api.cat_pictures_api.id
  parent_id   = aws_api_gateway_rest_api.cat_pictures_api.root_resource_id
  path_part   = "upload"
}

# Create a resource for the retrieve endpoint
resource "aws_api_gateway_resource" "retrieve_resource" {
  rest_api_id = aws_api_gateway_rest_api.cat_pictures_api.id
  parent_id   = aws_api_gateway_rest_api.cat_pictures_api.root_resource_id
  path_part   = "retrieve"
}

# Create a method for the upload endpoint
resource "aws_api_gateway_method" "upload_method" {
  rest_api_id   = aws_api_gateway_rest_api.cat_pictures_api.id
  resource_id   = aws_api_gateway_resource.upload_resource.id
  http_method   = "POST"
  authorization = "NONE"
}

# Create a method for the retrieve endpoint
resource "aws_api_gateway_method" "retrieve_method" {
  rest_api_id   = aws_api_gateway_rest_api.cat_pictures_api.id
  resource_id   = aws_api_gateway_resource.retrieve_resource.id
  http_method   = "GET"
  authorization = "NONE"
}

# Integrate the upload endpoint with the Lambda function
resource "aws_api_gateway_integration" "upload_integration" {
  rest_api_id             = aws_api_gateway_rest_api.cat_pictures_api.id
  resource_id             = aws_api_gateway_resource.upload_resource.id
  http_method             = aws_api_gateway_method.upload_method.http_method
  integration_http_method = "POST"
  type                    = "AWS_PROXY"
  uri                     = aws_lambda_function.cat_pictures_handler.invoke_arn
}

# Integrate the retrieve endpoint with the Lambda function
resource "aws_api_gateway_integration" "retrieve_integration" {
  rest_api_id             = aws_api_gateway_rest_api.cat_pictures_api.id
  resource_id             = aws_api_gateway_resource.retrieve_resource.id
  http_method             = aws_api_gateway_method.retrieve_method.http_method
  integration_http_method = "POST"
  type                    = "AWS_PROXY"
  uri                     = aws_lambda_function.cat_pictures_handler.invoke_arn
}

# Deploy the API Gateway
resource "aws_api_gateway_deployment" "cat_pictures_deployment" {
  rest_api_id = aws_api_gateway_rest_api.cat_pictures_api.id
  depends_on = [
    aws_api_gateway_integration.upload_integration,
    aws_api_gateway_integration.retrieve_integration
  ]
}

resource "aws_api_gateway_stage" "cat_pictures_stage" {
  rest_api_id   = aws_api_gateway_rest_api.cat_pictures_api.id
  deployment_id = aws_api_gateway_deployment.cat_pictures_deployment.id
  stage_name    = "prod"
}

output "api_endpoint" {
  value = "${aws_api_gateway_rest_api.cat_pictures_api.execution_arn}/prod"
}