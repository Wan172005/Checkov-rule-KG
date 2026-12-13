provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_role" "lambda_role" {
  name               = "lambda_execution_role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Effect    = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_policy_attachment" "lambda_logging" {
  name       = "lambda_logging_policy_attachment"
  roles      = [aws_iam_role.lambda_role.name]
  policies   = ["arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"]
}

resource "aws_s3_bucket" "cat_pictures" {
  bucket = "cat-pictures-bucket"
}

resource "aws_dynamodb_table" "cats" {
  name         = "cats"
  billing_mode = "PAY_PER_REQUEST"

  attribute {
    name = "name"
    type = "S"
  }

  hash_key = "name"
}

resource "aws_lambda_function" "caas_get" {
  function_name = "caas_get_function"
  role          = aws_iam_role.lambda_role.arn
  handler       = "index.getHandler"
  runtime       = "nodejs14.x"

  # Placeholder for the code source (should be zipped and uploaded to S3 for actual deployment)
  source_code_hash = filebase64sha256("path/to/get_function.zip")

  environment {
    S3_BUCKET = aws_s3_bucket.cat_pictures.bucket
    DYNAMODB_TABLE = aws_dynamodb_table.cats.name
  }
}

resource "aws_lambda_function" "caas_put" {
  function_name = "caas_put_function"
  role          = aws_iam_role.lambda_role.arn
  handler       = "index.putHandler"
  runtime       = "nodejs14.x"

  # Placeholder for the code source (should be zipped and uploaded to S3 for actual deployment)
  source_code_hash = filebase64sha256("path/to/put_function.zip")

  environment {
    S3_BUCKET = aws_s3_bucket.cat_pictures.bucket
    DYNAMODB_TABLE = aws_dynamodb_table.cats.name
  }
}

resource "aws_api_gateway_rest_api" "caas" {
  name        = "caas"
  description = "CaaS API"
}

resource "aws_api_gateway_resource" "caas_cat" {
  rest_api_id = aws_api_gateway_rest_api.caas.id
  parent_id   = aws_api_gateway_rest_api.caas.root_resource_id
  path_part   = "cat"
}

resource "aws_api_gateway_method" "caas_get" {
  rest_api_id   = aws_api_gateway_rest_api.caas.id
  resource_id   = aws_api_gateway_resource.caas_cat.id
  http_method   = "GET"
  authorization = "NONE"
}

resource "aws_api_gateway_method" "caas_put" {
  rest_api_id   = aws_api_gateway_rest_api.caas.id
  resource_id   = aws_api_gateway_resource.caas_cat.id
  http_method   = "PUT"
  authorization = "NONE"
}

resource "aws_api_gateway_integration" "caas_get_integration" {
  rest_api_id = aws_api_gateway_rest_api.caas.id
  resource_id = aws_api_gateway_resource.caas_cat.id
  http_method = aws_api_gateway_method.caas_get.http_method

  integration_http_method = "POST"
  type                    = "AWS_PROXY"
  uri                     = aws_lambda_function.caas_get.invoke_arn
}

resource "aws_api_gateway_integration" "caas_put_integration" {
  rest_api_id = aws_api_gateway_rest_api.caas.id
  resource_id = aws_api_gateway_resource.caas_cat.id
  http_method = aws_api_gateway_method.caas_put.http_method

  integration_http_method = "POST"
  type                    = "AWS_PROXY"
  uri                     = aws_lambda_function.caas_put.invoke_arn
}

resource "aws_lambda_permission" "allow_api_gateway_get" {
  statement_id  = "AllowExecutionFromAPIGatewayGet"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.caas_get.function_name
  principal     = "apigateway.amazonaws.com"

  # The source ARN for the permission
  source_arn = "${aws_api_gateway_rest_api.caas.execution_arn}/*/GET/cat"
}

resource "aws_lambda_permission" "allow_api_gateway_put" {
  statement_id  = "AllowExecutionFromAPIGatewayPut"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.caas_put.function_name
  principal     = "apigateway.amazonaws.com"

  # The source ARN for the permission
  source_arn = "${aws_api_gateway_rest_api.caas.execution_arn}/*/PUT/cat"
}