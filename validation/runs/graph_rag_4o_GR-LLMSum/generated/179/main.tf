provider "aws" {
  region = "us-east-1"
}

# IAM Role for SageMaker Notebook Instance
resource "aws_iam_role" "sagemaker_notebook_role" {
  name = "sagemaker-notebook-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "sagemaker.amazonaws.com"
        }
      }
    ]
  })
}

# IAM Policy for SageMaker Notebook Instance
resource "aws_iam_policy" "sagemaker_notebook_policy" {
  name        = "sagemaker-notebook-policy"
  description = "Policy for SageMaker Notebook Instance to access S3 and other services"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:ListBucket"
        ]
        Effect   = "Allow"
        Resource = "*"
      },
      {
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Effect   = "Allow"
        Resource = "*"
      }
    ]
  })
}

# Attach the policy to the IAM role
resource "aws_iam_role_policy_attachment" "sagemaker_notebook_policy_attachment" {
  role       = aws_iam_role.sagemaker_notebook_role.name
  policy_arn = aws_iam_policy.sagemaker_notebook_policy.arn
}

# SageMaker Notebook Instance
resource "aws_sagemaker_notebook_instance" "notebook" {
  name          = "my-sagemaker-notebook"
  instance_type = "ml.t2.medium"
  role_arn      = aws_iam_role.sagemaker_notebook_role.arn

  tags = {
    Environment = "Development"
    Project     = "SageMaker"
  }
}