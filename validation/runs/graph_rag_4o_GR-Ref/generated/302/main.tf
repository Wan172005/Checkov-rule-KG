provider "aws" {
  region = "us-east-1"
}

# S3 Bucket to store cat pictures
resource "aws_s3_bucket" "cat_pictures" {
  bucket = "cat-pictures-bucket"

  # Enable public read access for objects
  acl = "public-read"

  tags = {
    Name        = "CatPicturesBucket"
    Environment = "Production"
  }
}

# IAM Role for Lambda to access S3
resource "aws_iam_role" "lambda_s3_role" {
  name = "lambda_s3_role"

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

  tags = {
    Name = "LambdaS3Role"
  }
}

# IAM Policy for Lambda to access S3
resource "aws_iam_policy" "lambda_s3_policy" {
  name = "lambda_s3_policy"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "s3:PutObject",
          "s3:GetObject",
          "s3:ListBucket"
        ]
        Effect   = "Allow"
        Resource = [
          aws_s3_bucket.cat_pictures.arn,
          "${aws_s3_bucket.cat_pictures.arn}/*"
        ]
      }
    ]
  })
}

# Attach IAM Policy to IAM Role
resource "aws_iam_role_policy_attachment" "lambda_s3_policy_attachment" {
  role       = aws_iam_role.lambda_s3_role.name
  policy_arn = aws_iam_policy.lambda_s3_policy.arn
}

# Lambda Function to handle uploads and random retrievals
resource "aws_lambda_function" "cat_pictures_handler" {
  function_name = "cat_pictures_handler"
  runtime       = "python3.9"
  handler       = "lambda_function.lambda_handler"
  role          = aws_iam_role.lambda_s3_role.arn

  # Path to the deployment package (ZIP file containing the Lambda code)
  filename         = "cat_pictures_handler.zip"
  source_code_hash = filebase64sha256("cat_pictures_handler.zip")

  environment {
    variables = {
      BUCKET_NAME = aws_s3_bucket.cat_pictures.bucket
    }
  }

  tags = {
    Name = "CatPicturesHandler"
  }
}

# API Gateway to expose endpoints
resource "aws_apigatewayv2_api" "cat_pictures_api" {
  name          = "CatPicturesAPI"
  protocol_type = "HTTP"

  tags = {
    Name = "CatPicturesAPI"
  }
}

# API Gateway Integration with Lambda
resource "aws_apigatewayv2_integration" "lambda_integration" {
  api_id             = aws_apigatewayv2_api.cat_pictures_api.id
  integration_type   = "AWS_PROXY"
  integration_uri    = aws_lambda_function.cat_pictures_handler.invoke_arn
  payload_format_version = "2.0"
}

# API Gateway Route for Uploading Pictures
resource "aws_apigatewayv2_route" "upload_route" {
  api_id    = aws_apigatewayv2_api.cat_pictures_api.id
  route_key = "POST /upload"

  target = "integrations/${aws_apigatewayv2_integration.lambda_integration.id}"
}

# API Gateway Route for Retrieving Random Pictures
resource "aws_apigatewayv2_route" "random_route" {
  api_id    = aws_apigatewayv2_api.cat_pictures_api.id
  route_key = "GET /random"

  target = "integrations/${aws_apigatewayv2_integration.lambda_integration.id}"
}

# API Gateway Stage
resource "aws_apigatewayv2_stage" "default_stage" {
  api_id      = aws_apigatewayv2_api.cat_pictures_api.id
  name        = "default"
  auto_deploy = true
}

# Permissions for API Gateway to invoke Lambda
resource "aws_lambda_permission" "apigateway_permission" {
  statement_id  = "AllowAPIGatewayInvoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.cat_pictures_handler.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_apigatewayv2_api.cat_pictures_api.execution_arn}/*/*"
}