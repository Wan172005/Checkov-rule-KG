provider "aws" {
  region = "us-east-1"
}

# Create IAM Role for Fargate Profile
resource "aws_iam_role" "example" {
  name = "eks-fargate-profile-example"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = "sts:AssumeRole"
        Principal = {
          Service = "eks-fargate-pods.amazonaws.com"
        }
      }
    ]
  })
}

# Attach the AmazonEKSFargatePodExecutionRolePolicy to the IAM Role
resource "aws_iam_role_policy_attachment" "example_AmazonEKSFargatePodExecutionRolePolicy" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSFargatePodExecutionRolePolicy"
  role       = aws_iam_role.example.name
}

# Data source to fetch existing subnets
data "aws_subnets" "example" {
  filter {
    name   = "tag:kubernetes.io/cluster/example"
    values = ["owned"]
  }
}

# Create EKS Fargate Profile
resource "aws_eks_fargate_profile" "example" {
  cluster_name          = "example"
  fargate_profile_name  = "example-fargate-profile"
  pod_execution_role_arn = aws_iam_role.example.arn

  subnet_ids = data.aws_subnets.example.ids

  selector {
    namespace = "example"
  }
}