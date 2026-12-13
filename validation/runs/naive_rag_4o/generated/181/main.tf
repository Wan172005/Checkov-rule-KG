provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_role" "sagemaker_pipeline_role" {
  name = "sagemaker_pipeline_role"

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

resource "aws_iam_policy" "sagemaker_pipeline_policy" {
  name        = "sagemaker_pipeline_policy"
  description = "Policy for SageMaker pipeline execution"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:ListBucket",
          "sagemaker:*"
        ]
        Effect   = "Allow"
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "sagemaker_pipeline_policy_attachment" {
  role       = aws_iam_role.sagemaker_pipeline_role.name
  policy_arn = aws_iam_policy.sagemaker_pipeline_policy.arn
}

resource "aws_sagemaker_pipeline" "example" {
  pipeline_name         = "example-pipeline"
  pipeline_display_name = "Example Pipeline"
  role_arn              = aws_iam_role.sagemaker_pipeline_role.arn

  pipeline_definition = jsonencode({
    Version = "2020-12-01"
    Steps = [
      {
        Name       = "TestStep"
        Type       = "Fail"
        Arguments  = {
          ErrorMessage = "This is a test error message."
        }
      }
    ]
  })
}