provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

resource "aws_iam_role" "sagemaker_role" {
  name = "sagemaker-notebook-role"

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
  name        = "sagemaker-notebook-policy"
  description = "Policy for SageMaker Notebook Instance to access S3 and other AWS services"

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:ListBucket",
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents",
          "cloudwatch:PutMetricData"
        ],
        Effect   = "Allow",
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "sagemaker_policy_attachment" {
  role       = aws_iam_role.sagemaker_role.name
  policy_arn = aws_iam_policy.sagemaker_policy.arn
}

resource "aws_sagemaker_notebook_instance" "notebook" {
  name          = "my-sagemaker-notebook"
  instance_type = "ml.t2.medium"
  role_arn      = aws_iam_role.sagemaker_role.arn

  tags = {
    Name = "SageMakerNotebookInstance"
    Environment = "Development"
  }
}