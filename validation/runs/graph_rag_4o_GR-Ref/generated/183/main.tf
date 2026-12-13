provider "aws" {
  region = "us-east-1"
}

# Create an S3 bucket for storing model data
resource "aws_s3_bucket" "model_data_bucket" {
  bucket = "sagemaker-model-data-bucket"

  tags = {
    Name        = "SageMakerModelDataBucket"
    Environment = "Dev"
  }
}

# IAM Role for SageMaker execution
resource "aws_iam_role" "sagemaker_execution_role" {
  name = "sagemaker_execution_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "sagemaker.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}

# Attach a policy to the IAM role for S3 access
resource "aws_iam_policy" "sagemaker_s3_access_policy" {
  name        = "sagemaker_s3_access_policy"
  description = "Policy for SageMaker to access S3 bucket"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:ListBucket"
        ]
        Resource = [
          aws_s3_bucket.model_data_bucket.arn,
          "${aws_s3_bucket.model_data_bucket.arn}/*"
        ]
      }
    ]
  })
}

# Attach the policy to the IAM role
resource "aws_iam_role_policy_attachment" "sagemaker_s3_access_attachment" {
  role       = aws_iam_role.sagemaker_execution_role.name
  policy_arn = aws_iam_policy.sagemaker_s3_access_policy.arn
}

# SageMaker Model
resource "aws_sagemaker_model" "example_model" {
  name               = "example-sagemaker-model"
  execution_role_arn = aws_iam_role.sagemaker_execution_role.arn

  primary_container {
    image          = "123456789012.dkr.ecr.us-east-1.amazonaws.com/my-sagemaker-image:latest"
    model_data_url = "s3://${aws_s3_bucket.model_data_bucket.bucket}/model/model.tar.gz"
  }

  tags = {
    Name = "ExampleSageMakerModel"
  }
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
    Name = "ExampleEndpointConfig"
  }
}