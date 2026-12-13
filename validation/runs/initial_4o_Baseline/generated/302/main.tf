provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "cat_pictures" {
  bucket = "cat-pictures-bucket-${random_string.bucket_suffix.result}"
  acl    = "private"

  tags = {
    Name        = "Cat Pictures Bucket"
    Environment = "Dev"
  }
}

resource "random_string" "bucket_suffix" {
  length  = 8
  special = false
}

resource "aws_iam_role" "api_gateway_execution_role" {
  name               = "api_gateway_execution_role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Principal = {
        Service = "apigateway.amazonaws.com"
      }
      Effect    = "Allow"
      Sid       = "
    }]
  })
}

resource "aws_iam_policy" "s3_access_policy" {
  name        = "s3_access_policy"
  description = "Allow API Gateway to access S3 bucket"
  
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Action = [
        "s3:GetObject",
      ]
      Resource = "${aws_s3_bucket.cat_pictures.arn}/*"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "attach_policy" {
  policy_arn = aws_iam_policy.s3_access_policy.arn
  role       = aws_iam_role.api_gateway_execution_role.name
}

resource "aws_api_gateway_rest_api" "cat_api" {
  name        = "CatPicturesAPI"
  description = "API to upload and retrieve cat pictures"
}

resource "aws_api_gateway_resource" "cat" {
  rest_api_id = aws_api_gateway_rest_api.cat_api.id
  parent_id   = aws_api_gateway_rest_api.cat_api.root_resource_id
  path_part   = "cat"
}

resource "aws_api_gateway_method" "upload_cat" {
  rest_api_id   = aws_api_gateway_rest_api.cat_api.id
  resource_id   = aws_api_gateway_resource.cat.id
  http_method   = "POST"
  authorization = "NONE"

  method_response {
    status_code = "200"
  }
}

resource "aws_api_gateway_method" "get_random_cat" {
  rest_api_id   = aws_api_gateway_rest_api.cat_api.id
  resource_id   = aws_api_gateway_resource.cat.id
  http_method   = "GET"
  authorization = "NONE"

  method_response {
    status_code = "200"
  }
}

resource "aws_api_gateway_deployment" "cat_api_deployment" {
  rest_api_id = aws_api_gateway_rest_api.cat_api.id
  stage_name  = "prod"

  depends_on = [
    aws_api_gateway_method.upload_cat,
    aws_api_gateway_method.get_random_cat,
  ]
}