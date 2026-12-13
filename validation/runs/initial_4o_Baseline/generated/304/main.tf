provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "cat_picture_bucket" {
  bucket = "cat-picture-upload-bucket"
  acl    = "private"
}

resource "aws_dynamodb_table" "cat_picture_table" {
  name         = "CatPictures"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "id"

  attribute {
    name = "id"
    type = "S"
  }

  attribute {
    name = "uploaded_at"
    type = "S"
  }
}

resource "aws_iam_role" "lambda_role" {
  name = "LambdaExecutionRole"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Effect    = "Allow"
      Principal = {
        Service = "lambda.amazonaws.com"
      }
    }]
  })
}

resource "aws_iam_policy_attachment" "lambda_policy" {
  name       = "LambdaPolicyAttachment"
  roles      = [aws_iam_role.lambda_role.name]
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

resource "aws_lambda_function" "cat_picture_lambda" {
  function_name = "CatPictureFunction"
  handler       = "index.handler"
  runtime       = "nodejs14.x"
  role          = aws_iam_role.lambda_role.arn

  source_code_hash = filebase64sha256("lambda_function.zip")

  environment {
    S3_BUCKET_NAME      = aws_s3_bucket.cat_picture_bucket.bucket
    DYNAMODB_TABLE_NAME = aws_dynamodb_table.cat_picture_table.name
  }
}

resource "aws_api_gateway_rest_api" "cat_picture_api" {
  name        = "CatPictureAPI"
  description = "API for uploading and retrieving cat pictures."
}

resource "aws_api_gateway_resource" "cat_upload_resource" {
  rest_api_id = aws_api_gateway_rest_api.cat_picture_api.id
  parent_id   = aws_api_gateway_rest_api.cat_picture_api.root_resource_id
  path_part   = "upload"
}

resource "aws_api_gateway_resource" "cat_random_resource" {
  rest_api_id = aws_api_gateway_rest_api.cat_picture_api.id
  parent_id   = aws_api_gateway_rest_api.cat_picture_api.root_resource_id
  path_part   = "random"
}

resource "aws_api_gateway_method" "upload_cat_picture" {
  rest_api_id   = aws_api_gateway_rest_api.cat_picture_api.id
  resource_id   = aws_api_gateway_resource.cat_upload_resource.id
  http_method   = "POST"
  authorization = "NONE"
}

resource "aws_api_gateway_method" "get_random_cat_picture" {
  rest_api_id   = aws_api_gateway_rest_api.cat_picture_api.id
  resource_id   = aws_api_gateway_resource.cat_random_resource.id
  http_method   = "GET"
  authorization = "NONE"
}

resource "aws_lambda_permission" "allow_api_gateway" {
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.cat_picture_lambda.function_name
  principal     = "apigateway.amazonaws.com"

  # The source ARN is required to specify the resource invoking the Lambda function
  source_arn = "${aws_api_gateway_rest_api.cat_picture_api.execution_arn}/*/*"
}