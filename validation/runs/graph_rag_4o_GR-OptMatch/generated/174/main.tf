# Configure the AWS provider
provider "aws" {
  region = "us-west-2"
}

# Create a SageMaker Domain
resource "aws_sagemaker_domain" "example" {
  domain_name           = "example-domain"
  auth_mode             = "IAM"
  default_user_settings {
    execution_role = aws_iam_role.sagemaker_execution_role.arn
  }
}

# Create an IAM Role for SageMaker execution
resource "aws_iam_role" "sagemaker_execution_role" {
  name = "sagemaker-execution-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Effect    = "Allow"
        Principal = {
          Service = "sagemaker.amazonaws.com"
        }
      }
    ]
  })
}

# Attach a policy to the IAM Role
resource "aws_iam_role_policy" "sagemaker_execution_policy" {
  role = aws_iam_role.sagemaker_execution_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action   = [
          "s3:*",
          "logs:*",
          "cloudwatch:*",
          "ecr:*",
          "sagemaker:*"
        ]
        Effect   = "Allow"
        Resource = "*"
      }
    ]
  })
}

# Create a SageMaker Space
resource "aws_sagemaker_space" "example" {
  domain_id          = aws_sagemaker_domain.example.id
  space_name         = "example-space"
  space_display_name = "Example SageMaker Space"

  tags = {
    Environment = "Development"
    Project     = "AI-Research"
  }
}