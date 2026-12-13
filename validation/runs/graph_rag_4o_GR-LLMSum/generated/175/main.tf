provider "aws" {
  region = "us-east-1"
}

# Create a VPC
resource "aws_vpc" "sagemaker_vpc" {
  cidr_block = "10.0.0.0/16"
  tags = {
    Name = "sagemaker-vpc"
  }
}

# Create a subnet
resource "aws_subnet" "sagemaker_subnet" {
  vpc_id                  = aws_vpc.sagemaker_vpc.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "us-east-1a"
  map_public_ip_on_launch = true
  tags = {
    Name = "sagemaker-subnet"
  }
}

# Create an IAM role for SageMaker
resource "aws_iam_role" "sagemaker_execution_role" {
  name               = "sagemaker-execution-role"
  assume_role_policy = data.aws_iam_policy_document.sagemaker_assume_role_policy.json
}

data "aws_iam_policy_document" "sagemaker_assume_role_policy" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["sagemaker.amazonaws.com"]
    }
  }
}

# Attach a policy to the IAM role
resource "aws_iam_role_policy" "sagemaker_policy" {
  role = aws_iam_role.sagemaker_execution_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "s3:*",
          "logs:*",
          "cloudwatch:*",
          "ecr:*",
          "ec2:*"
        ]
        Effect   = "Allow"
        Resource = "*"
      }
    ]
  })
}

# Create a SageMaker domain
resource "aws_sagemaker_domain" "sagemaker_domain" {
  domain_name = "example-domain"
  auth_mode   = "IAM"
  vpc_id      = aws_vpc.sagemaker_vpc.id
  subnet_ids  = [aws_subnet.sagemaker_subnet.id]

  default_user_settings {
    execution_role = aws_iam_role.sagemaker_execution_role.arn
  }
}

# Create a SageMaker user profile
resource "aws_sagemaker_user_profile" "sagemaker_user_profile" {
  domain_id         = aws_sagemaker_domain.sagemaker_domain.id
  user_profile_name = "example-user-profile"
}

# Create a SageMaker app configured as a JupyterServer
resource "aws_sagemaker_app" "sagemaker_jupyter_app" {
  domain_id         = aws_sagemaker_domain.sagemaker_domain.id
  user_profile_name = aws_sagemaker_user_profile.sagemaker_user_profile.user_profile_name
  app_name          = "example-jupyter-app"
  app_type          = "JupyterServer"
}