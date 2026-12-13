terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-west-2" # Specify the AWS region
}

resource "aws_eks_cluster" "example" {
  name     = "example"
  role_arn = aws_iam_role.eks_cluster_role.arn

  vpc_config {
    subnet_ids = ["subnet-12345678", "subnet-87654321"] # Replace with your actual subnet IDs
  }
}

resource "aws_iam_role" "eks_cluster_role" {
  name = "eks-cluster-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Effect    = "Allow"
        Principal = {
          Service = "eks.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_eks_identity_provider_config" "oidc_provider" {
  cluster_name = aws_eks_cluster.example.name

  oidc {
    client_id                     = "your-client-id" # Replace with your actual client ID
    identity_provider_config_name = "example-oidc-provider" # Replace with your desired config name
    issuer_url                    = "https://your-issuer-url.com" # Replace with your actual issuer URL
  }
}