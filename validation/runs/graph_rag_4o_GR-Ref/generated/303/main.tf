provider "aws" {
  region = "us-east-1"
}

# S3 Bucket to store cat pictures
resource "aws_s3_bucket" "cat_pictures" {
  bucket = "cat-pictures-bucket"

  acl = "private"

  tags = {
    Name        = "CatPicturesBucket"
    Environment = "Production"
  }

  # Enable public read access for retrieving pictures
  policy = <<POLICY
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "PublicReadGetObject",
      "Effect": "Allow",
      "Principal": "*",
      "Action": "s3:GetObject",
      "Resource": "arn:aws:s3:::cat-pictures-bucket/*"
    }
  ]
}
POLICY
}

# IAM Role for Lambda Functions
data "aws_iam_policy_document" "lambda_assume_role_policy" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "lambda_role" {
  name               = "lambda_execution_role"
  assume_role_policy = data.aws_iam_policy_document.lambda_assume_role_policy.json

  tags = {
    Name = "LambdaExecutionRole"
  }
}

resource "aws_iam_policy" "lambda_s3_policy" {
  name        = "LambdaS3AccessPolicy"
  description = "Policy for Lambda to access S3 bucket"

  policy = <<POLICY
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "s3:PutObject",
        "s3:GetObject",
        "s3:ListBucket"
      ],
      "Resource": [
        "arn:aws:s3:::cat-pictures-bucket",
        "arn:aws:s3:::cat-pictures-bucket/*"
      ]
    }
  ]
}
POLICY
}

resource "aws_iam_role_policy_attachment" "lambda_s3_policy_attachment" {
  policy_arn = aws_iam_policy.lambda_s3_policy.arn
  role       = aws_iam_role.lambda_role.name
}

# Lambda Function for Uploading Cat Pictures
resource "aws_lambda_function" "upload_function" {
  function_name = "upload_cat_picture"
  runtime       = "python3.9"
  role          = aws_iam_role.lambda_role.arn
  handler       = "upload.lambda_handler"

  s3_bucket = aws_s3_bucket.cat_pictures.id
  s3_key    = "lambda/upload.zip"

  source_code_hash = filebase64sha256("upload.zip")

  environment {
    variables = {
      BUCKET_NAME = aws_s3_bucket.cat_pictures.bucket
    }
  }

  tags = {
    Name = "UploadCatPictureFunction"
  }
}

# Lambda Function for Retrieving Random Cat Pictures
resource "aws_lambda_function" "retrieve_function" {
  function_name = "retrieve_random_cat_picture"
  runtime       = "python3.9"
  role          = aws_iam_role.lambda_role.arn
  handler       = "retrieve.lambda_handler"

  s3_bucket = aws_s3_bucket.cat_pictures.id
  s3_key    = "lambda/retrieve.zip"

  source_code_hash = filebase64sha256("retrieve.zip")

  environment {
    variables = {
      BUCKET_NAME = aws_s3_bucket.cat_pictures.bucket
    }
  }

  tags = {
    Name = "RetrieveRandomCatPictureFunction"
  }
}

# API Gateway
resource "aws_api_gateway_rest_api" "cat_api" {
  name        = "CatPicturesAPI"
  description = "API for uploading and retrieving cat pictures"
}

resource "aws_api_gateway_resource" "upload_resource" {
  rest_api_id = aws_api_gateway_rest_api.cat_api.id
  parent_id   = aws_api_gateway_rest_api.cat_api.root_resource_id
  path_part   = "upload"
}

resource "aws_api_gateway_resource" "random_resource" {
  rest_api_id = aws_api_gateway_rest_api.cat_api.id
  parent_id   = aws_api_gateway_rest_api.cat_api.root_resource_id
  path_part   = "random"
}

resource "aws_api_gateway_method" "upload_method" {
  rest_api_id   = aws_api_gateway_rest_api.cat_api.id
  resource_id   = aws_api_gateway_resource.upload_resource.id
  http_method   = "POST"
  authorization = "NONE"
}

resource "aws_api_gateway_method" "random_method" {
  rest_api_id   = aws_api_gateway_rest_api.cat_api.id
  resource_id   = aws_api_gateway_resource.random_resource.id
  http_method   = "GET"
  authorization = "NONE"
}

resource "aws_api_gateway_integration" "upload_integration" {
  rest_api_id = aws_api_gateway_rest_api.cat_api.id
  resource_id = aws_api_gateway_resource.upload_resource.id
  http_method = aws_api_gateway_method.upload_method.http_method

  integration_http_method = "POST"
  type                    = "AWS_PROXY"
  uri                     = aws_lambda_function.upload_function.invoke_arn
}

resource "aws_api_gateway_integration" "random_integration" {
  rest_api_id = aws_api_gateway_rest_api.cat_api.id
  resource_id = aws_api_gateway_resource.random_resource.id
  http_method = aws_api_gateway_method.random_method.http_method

  integration_http_method = "POST"
  type                    = "AWS_PROXY"
  uri                     = aws_lambda_function.retrieve_function.invoke_arn
}

resource "aws_lambda_permission" "upload_permission" {
  statement_id  = "AllowAPIGatewayInvokeUpload"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.upload_function.function_name
  principal     = "apigateway.amazonaws.com"
}

resource "aws_lambda_permission" "random_permission" {
  statement_id  = "AllowAPIGatewayInvokeRandom"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.retrieve_function.function_name
  principal     = "apigateway.amazonaws.com"
}

resource "aws_api_gateway_deployment" "cat_api_deployment" {
  rest_api_id = aws_api_gateway_rest_api.cat_api.id
  depends_on = [
    aws_api_gateway_integration.upload_integration,
    aws_api_gateway_integration.random_integration
  ]
}