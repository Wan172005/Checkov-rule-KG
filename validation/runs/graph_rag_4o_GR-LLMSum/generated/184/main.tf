provider "aws" {
  region = "us-east-1"
}

# SageMaker Model
resource "aws_sagemaker_model" "example_model" {
  name          = "example-model"
  execution_role_arn = aws_iam_role.sagemaker_execution_role.arn
  primary_container {
    image         = "123456789012.dkr.ecr.us-east-1.amazonaws.com/my-sagemaker-image:latest"
    model_data_url = "s3://my-sagemaker-model-data/model.tar.gz"
  }
}

# IAM Role for SageMaker
resource "aws_iam_role" "sagemaker_execution_role" {
  name = "sagemaker_execution_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Action    = "sts:AssumeRole",
        Effect    = "Allow",
        Principal = {
          Service = "sagemaker.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_policy" "sagemaker_policy" {
  name = "sagemaker_policy"

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:ListBucket"
        ],
        Effect   = "Allow",
        Resource = [
          "arn:aws:s3:::my-sagemaker-model-data",
          "arn:aws:s3:::my-sagemaker-model-data/*"
        ]
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "sagemaker_policy_attachment" {
  role       = aws_iam_role.sagemaker_execution_role.name
  policy_arn = aws_iam_policy.sagemaker_policy.arn
}

# SageMaker Endpoint Configuration
resource "aws_sagemaker_endpoint_configuration" "example_endpoint_config" {
  name = "example-endpoint-config"

  production_variants {
    variant_name           = "variant-1"
    model_name             = aws_sagemaker_model.example_model.name
    initial_instance_count = 1
    instance_type          = "ml.t2.medium"
  }

  tags = {
    Name = "example-endpoint-config"
  }
}

# SageMaker Endpoint
resource "aws_sagemaker_endpoint" "example_endpoint" {
  name                 = "example-endpoint"
  endpoint_config_name = aws_sagemaker_endpoint_configuration.example_endpoint_config.name

  tags = {
    Name = "example-endpoint"
  }
}