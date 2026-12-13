provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_role" "sagemaker_notebook_role" {
  name               = "sagemaker-notebook-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Effect    = "Allow"
      Principal = {
        Service = "sagemaker.amazonaws.com"
      }
    }]
  })
}

resource "aws_iam_policy" "sagemaker_policy" {
  name        = "SageMakerPolicy"
  description = "SageMaker access policy"
  policy      = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Action = [
        "s3:*",
        "logs:*",
        "cloudwatch:*"
      ]
      Resource = "*"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "sagemaker_attach" {
  role       = aws_iam_role.sagemaker_notebook_role.name
  policy_arn = aws_iam_policy.sagemaker_policy.arn
}

resource "aws_sagemaker_notebook_instance" "example" {
  notebook_instance_name = "example-notebook-instance"
  instance_type         = "ml.t2.medium"
  role_arn              = aws_iam_role.sagemaker_notebook_role.arn

  lifecycle {
    create_before_destroy = true
  }
}