provider "aws" {
  region = "us-east-1"
}

# IAM Role for SageMaker Pipeline
resource "aws_iam_role" "sagemaker_pipeline_role" {
  name = "sagemaker_pipeline_role"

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

# IAM Policy for SageMaker Pipeline Role
resource "aws_iam_policy" "sagemaker_pipeline_policy" {
  name        = "sagemaker_pipeline_policy"
  description = "Policy for SageMaker Pipeline to access required resources"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "sagemaker:*",
          "s3:*",
          "logs:*",
          "cloudwatch:*"
        ]
        Resource = "*"
      }
    ]
  })
}

# Attach Policy to Role
resource "aws_iam_role_policy_attachment" "sagemaker_pipeline_role_attachment" {
  role       = aws_iam_role.sagemaker_pipeline_role.name
  policy_arn = aws_iam_policy.sagemaker_pipeline_policy.arn
}

# SageMaker Pipeline Resource
resource "aws_sagemaker_pipeline" "example" {
  pipeline_name         = "example-pipeline"
  pipeline_display_name = "Example Pipeline"
  role_arn              = aws_iam_role.sagemaker_pipeline_role.arn

  pipeline_definition = jsonencode({
    Version = "2020-12-01"
    Steps = [
      {
        Name = "ExampleStep"
        Type = "Fail"
        Arguments = {
          ErrorMessage = "This is a test step that always fails."
        }
      }
    ]
  })

  tags = {
    Environment = "Development"
    Project     = "SageMakerPipeline"
  }
}