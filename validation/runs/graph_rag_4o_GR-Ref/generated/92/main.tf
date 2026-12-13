provider "aws" {
  region = "us-east-1"
}

# Define the IAM Role for the Principal
resource "aws_iam_role" "example_role" {
  name = "example-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "eks.amazonaws.com"
        }
      },
    ]
  })
}

# Define the EKS Cluster
resource "aws_eks_cluster" "example_cluster" {
  name     = "example-cluster"
  role_arn = aws_iam_role.example_role.arn
  version  = "1.24"

  vpc_config {
    subnet_ids = [
      "subnet-12345678", # Replace with actual subnet IDs
      "subnet-87654321"
    ]
  }
}

# Associate the Access Policy with the EKS Cluster
resource "aws_eks_access_policy_association" "example" {
  cluster_name  = aws_eks_cluster.example_cluster.name
  policy_arn    = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSViewPolicy" # Replace with actual policy ARN
  principal_arn = aws_iam_role.example_role.arn

  access_scope {
    type       = "namespace"
    namespaces = ["example-namespace"] # Replace with actual namespace
  }
}