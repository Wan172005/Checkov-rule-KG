provider "aws" {
  region = "us-east-1"
}

# IAM Role for SageMaker Notebook Instance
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
  description = "Policy for SageMaker Notebook Instance to access S3 and other AWS services"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:ListBucket",
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents",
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

# Attach Policy to Role
resource "aws_iam_role_policy_attachment" "sagemaker_policy_attachment" {
  role       = aws_iam_role.sagemaker_role.name
  policy_arn = aws_iam_policy.sagemaker_policy.arn
}

# SageMaker Code Repository
resource "aws_sagemaker_code_repository" "code_repo" {
  code_repository_name = "terraform-provider-aws-repo"

  git_config {
    repository_url = "https://github.com/hashicorp/terraform-provider-aws.git"
  }
}

# SageMaker Notebook Instance
resource "aws_sagemaker_notebook_instance" "notebook_instance" {
  name          = "my-notebook-instance"
  role_arn      = aws_iam_role.sagemaker_role.arn
  instance_type = "ml.t2.medium"

  default_code_repository = aws_sagemaker_code_repository.code_repo.code_repository_name

  tags = {
    Name = "SageMakerNotebookInstance"
  }
}