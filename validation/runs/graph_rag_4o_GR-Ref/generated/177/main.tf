provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

# IAM Role for SageMaker
data "aws_iam_policy_document" "sagemaker_assume_role_policy" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["sagemaker.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "sagemaker_role" {
  name               = "sagemaker_execution_role"
  assume_role_policy = data.aws_iam_policy_document.sagemaker_assume_role_policy.json

  tags = {
    Name = "SageMakerExecutionRole"
  }
}

resource "aws_iam_role_policy" "sagemaker_policy" {
  name   = "sagemaker_policy"
  role   = aws_iam_role.sagemaker_role.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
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
        ],
        Effect   = "Allow",
        Resource = "*"
      }
    ]
  })
}

# SageMaker Image Resource
resource "aws_sagemaker_image" "example" {
  image_name = "example-sagemaker-image"
  role_arn   = aws_iam_role.sagemaker_role.arn

  description = "An example SageMaker image"
  display_name = "ExampleImage"

  tags = {
    Environment = "Development"
    Project     = "SageMaker"
  }
}