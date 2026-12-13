provider "aws" {
  region = "us-east-1"
}

# Create a VPC
resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"

  tags = {
    Name = "sagemaker-vpc"
  }
}

# Create a Subnet
resource "aws_subnet" "main" {
  vpc_id     = aws_vpc.main.id
  cidr_block = "10.0.1.0/24"

  tags = {
    Name = "sagemaker-subnet"
  }
}

# Create an IAM Role for SageMaker
data "aws_iam_policy_document" "sagemaker_assume_role_policy" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["sagemaker.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "sagemaker_execution_role" {
  name               = "sagemaker_execution_role"
  assume_role_policy = data.aws_iam_policy_document.sagemaker_assume_role_policy.json

  tags = {
    Name = "sagemaker-execution-role"
  }
}

# Create a SageMaker Domain
resource "aws_sagemaker_domain" "main" {
  domain_name = "example-domain"
  auth_mode   = "IAM"
  vpc_id      = aws_vpc.main.id
  subnet_ids  = [aws_subnet.main.id]

  default_user_settings {
    execution_role = aws_iam_role.sagemaker_execution_role.arn
  }

  tags = {
    Name = "sagemaker-domain"
  }
}

# Create a SageMaker User Profile
resource "aws_sagemaker_user_profile" "main" {
  domain_id         = aws_sagemaker_domain.main.id
  user_profile_name = "example-user-profile"

  tags = {
    Name = "sagemaker-user-profile"
  }
}

# Create a SageMaker App configured as a JupyterServer
resource "aws_sagemaker_app" "jupyter_server" {
  domain_id         = aws_sagemaker_domain.main.id
  user_profile_name = aws_sagemaker_user_profile.main.user_profile_name
  app_name          = "example-jupyter-server"
  app_type          = "JupyterServer"

  tags = {
    Name = "sagemaker-jupyter-server"
  }
}