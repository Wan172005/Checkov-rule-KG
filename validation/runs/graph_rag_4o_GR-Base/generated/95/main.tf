provider "aws" {
  region = "us-east-1"
}

# IAM Role for EKS Fargate Profile
resource "aws_iam_role" "example" {
  name = "example"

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

# EKS Fargate Profile
resource "aws_eks_fargate_profile" "example" {
  cluster_name          = "example"
  fargate_profile_name  = "example-fargate-profile"
  pod_execution_role_arn = aws_iam_role.example.arn

  subnet_ids = [
    "subnet-0123456789abcdef0", # Replace with actual subnet IDs
    "subnet-abcdef0123456789"   # Replace with actual subnet IDs
  ]

  selector {
    namespace = "example"
  }
}