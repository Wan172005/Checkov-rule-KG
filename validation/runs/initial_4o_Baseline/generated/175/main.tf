provider "aws" {
  region = "us-west-2"
}

resource "aws_iam_role" "sagemaker_role" {
  name = "sagemaker-jupyter-server-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Principal = {
          Service = "sagemaker.amazonaws.com"
        }
        Effect = "Allow"
        Sid = "
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "sagemaker_policy_attachment" {
  role       = aws_iam_role.sagemaker_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonSageMakerFullAccess"
}

resource "aws_sagemaker_notebook_instance" "jupyter_server" {
  notebook_instance_name = "jupyter-server-instance"
  instance_type         = "ml.t2.medium"
  role_arn              = aws_iam_role.sagemaker_role.arn

  lifecycle {
    create_before_destroy = true
  }
}