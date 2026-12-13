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
        Action = "sts:AssumeRole"
        Effect = "Allow"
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

# Define the EKS Fargate Profile
resource "aws_eks_fargate_profile" "example" {
  cluster_name          = "example" # Name of the existing EKS cluster
  fargate_profile_name  = "example-fargate-profile"
  pod_execution_role_arn = aws_iam_role.example.arn

  # Specify Subnet IDs
  subnet_ids = [
    "subnet-0abcd1234efgh5678", # Replace with actual subnet IDs
    "subnet-1abcd1234efgh5678"  # Replace with actual subnet IDs
  ]

  # Selector for namespace 'example'
  selector {
    namespace = "example"
  }
}