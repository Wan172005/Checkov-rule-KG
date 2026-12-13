provider "aws" {
  region = "us-east-1"
}

# IAM Role for SageMaker
resource "aws_iam_role" "sagemaker_role" {
  name = "sagemaker-notebook-role"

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

# IAM Policy for SageMaker Role
resource "aws_iam_policy" "sagemaker_policy" {
  name        = "sagemaker-notebook-policy"
  description = "Policy for SageMaker notebook instance to access resources"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = [
          "s3:*",
          "sagemaker:*",
          "cloudwatch:*",
          "logs:*",
          "ecr:GetAuthorizationToken",
          "ecr:BatchCheckLayerAvailability",
          "ecr:GetDownloadUrlForLayer",
          "ecr:BatchGetImage"
        ]
        Resource = "*"
      }
    ]
  })
}

# Attach the policy to the role
resource "aws_iam_role_policy_attachment" "sagemaker_role_attachment" {
  role       = aws_iam_role.sagemaker_role.name
  policy_arn = aws_iam_policy.sagemaker_policy.arn
}

# SageMaker Code Repository
resource "aws_sagemaker_code_repository" "example" {
  code_repository_name = "example-code-repo"

  git_config {
    repository_url = "https://github.com/hashicorp/terraform-provider-aws.git"
  }
}

# SageMaker Notebook Instance
resource "aws_sagemaker_notebook_instance" "notebook" {
  name                    = "example-notebook-instance"
  instance_type           = "ml.t2.medium"
  role_arn                = aws_iam_role.sagemaker_role.arn
  default_code_repository = aws_sagemaker_code_repository.example.code_repository_name

  tags = {
    Environment = "Development"
    Name        = "SageMakerNotebook"
  }
}