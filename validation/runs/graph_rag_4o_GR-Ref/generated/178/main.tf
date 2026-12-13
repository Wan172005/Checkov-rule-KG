provider "aws" {
  region = "us-east-1"
}

# IAM Role for SageMaker
resource "aws_iam_role" "sagemaker_execution_role" {
  name = "sagemaker_execution_role"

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

  tags = {
    Name = "SageMakerExecutionRole"
  }
}

# Attach a policy to the IAM role for SageMaker permissions
resource "aws_iam_role_policy_attachment" "sagemaker_policy_attachment" {
  role       = aws_iam_role.sagemaker_execution_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSageMakerFullAccess"
}

# SageMaker Model
resource "aws_sagemaker_model" "kmeans_model" {
  name              = "kmeans-model"
  execution_role_arn = aws_iam_role.sagemaker_execution_role.arn

  primary_container {
    image = "174872318107.dkr.ecr.us-east-1.amazonaws.com/kmeans:latest" # Replace with the correct k-means image ARN
  }

  tags = {
    Name = "KMeansModel"
  }
}