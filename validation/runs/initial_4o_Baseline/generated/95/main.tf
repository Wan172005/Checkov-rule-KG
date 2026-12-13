provider "aws" {
  region = "us-west-2"
}

resource "aws_iam_role" "example" {
  name               = "example"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Principal = {
        Service = "eks-fargate.amazonaws.com"
      }
      Effect = "Allow"
      Sid    = "
    }]
  })
}

resource "aws_eks_cluster" "example" {
  name     = "example"
  role_arn = aws_iam_role.example.arn

  # Additional required configurations for the EKS cluster
  version = "1.21"

  vpc_config {
    subnet_ids = ["subnet-12345678", "subnet-87654321"] # Replace with your actual subnet IDs

    endpoint_private_access = true
    endpoint_public_access  = false
  }
}

resource "aws_eks_fargate_profile" "example" {
  cluster_name           = aws_eks_cluster.example.name
  fargate_profile_name   = "example"
  pod_execution_role_arn = aws_iam_role.example.arn

  selector {
    namespace = "example"
  }

  subnet_ids = ["subnet-12345678", "subnet-87654321"] # Replace with your actual subnet IDs
}