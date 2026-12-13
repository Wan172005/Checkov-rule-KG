provider "aws" {
  region = "us-west-2"
}

resource "aws_iam_role" "sagemaker_role" {
  name = "sagemaker-execution-role"
  
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Principal = {
          Service = "sagemaker.amazonaws.com"
        }
        Effect    = "Allow"
        Sid       = "
      },
    ]
  })
}

resource "aws_iam_role_policy" "sagemaker_policy" {
  name = "sagemaker-policy"
  role = aws_iam_role.sagemaker_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action   = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:ListBucket"
        ]
        Effect   = "Allow"
        Resource = "*"
      }
    ]
  })
}

resource "aws_sagemaker_model" "example_model" {
  name               = "example-sagemaker-model"
  execution_role_arn = aws_iam_role.sagemaker_role.arn
  primary_container {
    image      = "123456789012.dkr.ecr.us-west-2.amazonaws.com/my-sagemaker-image:latest"
    model_data_url = "s3://my-bucket/models/my-model.tar.gz"
  }
}

resource "aws_sagemaker_endpoint_configuration" "example_endpoint_config" {
  name = "example-endpoint-config"

  production_variants {
    variant_name = "AllTraffic"
    model_name   = aws_sagemaker_model.example_model.name
    initial_instance_count = 1
    instance_type = "ml.m5.large"
  }
}