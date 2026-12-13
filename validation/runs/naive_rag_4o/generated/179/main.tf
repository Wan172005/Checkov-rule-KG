provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

# IAM Role for SageMaker Notebook Instance
resource "aws_iam_role" "sagemaker_role" {
  name = "sagemaker-notebook-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Effect = "Allow",
        Principal = {
          Service = "sagemaker.amazonaws.com"
        },
        Action = "sts:AssumeRole"
      }
    ]
  })
}

# IAM Policy for SageMaker Notebook Instance Role
resource "aws_iam_policy" "sagemaker_policy" {
  name        = "sagemaker-notebook-policy"
  description = "Policy for SageMaker Notebook Instance to access S3 and other AWS services"

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Effect   = "Allow",
        Action   = [
          "s3:*",
          "logs:*",
          "cloudwatch:*",
          "ec2:Describe*"
        ],
        Resource = "*"
      }
    ]
  })
}

# Attach the policy to the IAM role
resource "aws_iam_role_policy_attachment" "sagemaker_policy_attachment" {
  role       = aws_iam_role.sagemaker_role.name
  policy_arn = aws_iam_policy.sagemaker_policy.arn
}

# SageMaker Notebook Instance
resource "aws_sagemaker_notebook_instance" "notebook" {
  name          = "example-notebook-instance"
  instance_type = "ml.t2.medium"
  role_arn      = aws_iam_role.sagemaker_role.arn

  # Optional: Enable internet access
  direct_internet_access = "Enabled"

  # Optional: Default storage volume size (5 GB by default)
  volume_size = 5
}