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

# Create a Subnet
resource "aws_subnet" "sagemaker_subnet" {
  vpc_id                  = aws_vpc.sagemaker_vpc.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "us-east-1a"
  map_public_ip_on_launch = true
  tags = {
    Name = "sagemaker-subnet"
  }
}

# Create an IAM Role for SageMaker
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

# Attach a policy to the IAM Role
resource "aws_iam_role_policy_attachment" "sagemaker_policy_attachment" {
  role       = aws_iam_role.sagemaker_execution_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSageMakerFullAccess"
}

# Create a SageMaker Domain
resource "aws_sagemaker_domain" "sagemaker_domain" {
  domain_name = "example-domain"
  auth_mode   = "IAM"
  vpc_id      = aws_vpc.sagemaker_vpc.id
  subnet_ids  = [aws_subnet.sagemaker_subnet.id]

  default_user_settings {
    execution_role = aws_iam_role.sagemaker_execution_role.arn
  }

  default_space_settings {
    execution_role = aws_iam_role.sagemaker_execution_role.arn
  }

  tags = {
    Name = "sagemaker-domain"
  }
}

# Create a SageMaker Space
resource "aws_sagemaker_space" "sagemaker_space" {
  domain_id         = aws_sagemaker_domain.sagemaker_domain.id
  space_name        = "example-space"
  space_display_name = "Example Space"

  tags = {
    Name = "sagemaker-space"
  }
}