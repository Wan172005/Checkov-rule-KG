provider "aws" {
  region = "us-west-2"
}

resource "aws_iam_role" "sagemaker_role" {
  name               = "sagemaker-notebook-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "sagemaker.amazonaws.com"
        }
      },
    ]
  })
}

resource "aws_iam_role_policy_attachment" "sagemaker_policy_attachment" {
  role       = aws_iam_role.sagemaker_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonSageMakerFullAccess"
}

resource "aws_sagemaker_notebook_instance" "example" {
  name                = "example-notebook-instance"
  instance_type      = "ml.t2.medium"
  role_arn           = aws_iam_role.sagemaker_role.arn
  lifecycle_config_name = "example-lifecycle-config" # Optional, can be removed if not using lifecycle config.
  direct_internet_access = "Enabled"

  tags = {
    Name = "ExampleSageMakerNotebook"
  }
}