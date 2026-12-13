provider "aws" {
  region = "us-east-1"
}

# IAM Role for Principal
resource "aws_iam_role" "example_principal" {
  name = "example-principal-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "eks.amazonaws.com"
        }
      }
    ]
  })
}

# EKS Access Policy Association
resource "aws_eks_access_policy_association" "example" {
  cluster_name  = "example-cluster" # Replace with your EKS cluster name
  policy_arn    = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSViewPolicy" # Replace with your policy ARN
  principal_arn = aws_iam_role.example_principal.arn

  access_scope {
    type       = "namespace"
    namespaces = ["example-namespace"] # Replace with your desired namespace
  }
}