provider "aws" {
  region = "us-east-1"
}

# S3 Bucket for storing cat pictures
resource "aws_s3_bucket" "cat_pictures" {
  bucket = "cat-pictures-bucket"
  acl    = "private"
}

# DynamoDB Table for storing cat metadata
resource "aws_dynamodb_table" "cat_metadata" {
  name           = "cat_metadata"
  billing_mode   = "PAY_PER_REQUEST"
  hash_key       = "name"

  attribute {
    name = "name"
    type = "S"
  }
}

# IAM Role for Lambda functions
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
  name               = "lambda_execution_role"
  assume_role_policy = data.aws_iam_policy_document.lambda_assume_role.json
}

# IAM Policy for Lambda to access S3 and DynamoDB
data "aws_iam_policy_document" "lambda_policy" {
  statement {
    effect = "Allow"

    actions = [
      "s3:GetObject",
      "s3:PutObject",
      "dynamodb:GetItem",
      "dynamodb:PutItem"
    ]

    resources = [
      aws_s3_bucket.cat_pictures.arn,
      "${aws_s3_bucket.cat_pictures.arn}/*",
      aws_dynamodb_table.cat_metadata.arn
    ]
  }
}

resource "aws_iam_policy" "lambda_policy" {
  name   = "lambda_policy"
  policy = data.aws_iam_policy_document.lambda_policy.json
}

resource "aws_iam_role_policy_attachment" "lambda_policy_attachment" {
  role       = aws_iam_role.lambda_role.name
  policy_arn = aws_iam_policy.lambda_policy.arn
}

# Lambda Function for GET method
resource "aws_lambda_function" "get_cat" {
  filename         = "get_cat.zip"
  function_name    = "get_cat_function"
  role             = aws_iam_role.lambda_role.arn
  handler          = "get_cat.lambda_handler"
  runtime          = "python3.12"
  source_code_hash = filebase64sha256("get_cat.zip")
}

# Lambda Function for PUT method
resource "aws_lambda_function" "put_cat" {
  filename         = "put_cat.zip"
  function_name    = "put_cat_function"
  role             = aws_iam_role.lambda_role.arn
  handler          = "put_cat.lambda_handler"
  runtime          = "python3.12"
  source_code_hash = filebase64sha256("put_cat.zip")
}

# API Gateway REST API
resource "aws_api_gateway_rest_api" "caas" {
  name        = "caas"
  description = "Cat as a Service API"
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

# API Gateway Method for PUT
resource "aws_api_gateway_method" "caas_put" {
  rest_api_id   = aws_api_gateway_rest_api.caas.id
  resource_id   = aws_api_gateway_resource.caas_cat.id
  http_method   = "PUT"
  authorization = "NONE"
}

# API Gateway Integration for GET
resource "aws_api_gateway_integration" "get_integration" {
  rest_api_id             = aws_api_gateway_rest_api.caas.id
  resource_id             = aws_api_gateway_resource.caas_cat.id
  http_method             = aws_api_gateway_method.caas_get.http_method
  integration_http_method = "POST"
  type                    = "AWS_PROXY"
  uri                     = aws_lambda_function.get_cat.invoke_arn
}

# API Gateway Integration for PUT
resource "aws_api_gateway_integration" "put_integration" {
  rest_api_id             = aws_api_gateway_rest_api.caas.id
  resource_id             = aws_api_gateway_resource.caas_cat.id
  http_method             = aws_api_gateway_method.caas_put.http_method
  integration_http_method = "POST"
  type                    = "AWS_PROXY"
  uri                     = aws_lambda_function.put_cat.invoke_arn
}

# Lambda Permission for GET
resource "aws_lambda_permission" "get_permission" {
  statement_id  = "AllowExecutionFromAPIGatewayForGET"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.get_cat.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_api_gateway_rest_api.caas.execution_arn}/*/GET/cat"
}

# Lambda Permission for PUT
resource "aws_lambda_permission" "put_permission" {
  statement_id  = "AllowExecutionFromAPIGatewayForPUT"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.put_cat.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_api_gateway_rest_api.caas.execution_arn}/*/PUT/cat"
}