provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_role" "sagemaker_domain_role" {
  name = "sagemakerDomainRole"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Principal = {
          Service = "sagemaker.amazonaws.com"
        }
        Effect = "Allow"
        Sid    = "
      },
    ]
  })
}

resource "aws_sagemaker_domain" "example" {
  domain_name = "example-domain"
  auth_mode   = "IAM"

  subnet_id = aws_subnet.example.id
  vpc_id    = aws_vpc.example.id

  app_network_access_type = "PublicInternetOnly"
  default_user_settings {
    execution_role = aws_iam_role.sagemaker_domain_role.arn
  }
}

resource "aws_vpc" "example" {
  cidr_block = "10.0.0.0/16"
}

resource "aws_subnet" "example" {
  vpc_id            = aws_vpc.example.id
  cidr_block        = "10.0.1.0/24"
  availability_zone = "us-east-1a"
}