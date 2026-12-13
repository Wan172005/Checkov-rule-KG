provider "aws" {
  region = "us-east-1"
}

# Define an IAM role to act as the principal
resource "aws_iam_role" "example" {
  name = "example-eks-access-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "eks.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}

# Attach a policy to the IAM role (example policy for EKS access)
resource "aws_iam_role_policy" "example" {
  name   = "example-eks-access-policy"
  role   = aws_iam_role.example.name
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = [
          "eks:DescribeCluster",
          "eks:ListClusters"
        ]
        Resource = "*"
      }
    ]
  })
}

# Define an EKS cluster
resource "aws_eks_cluster" "example" {
  name     = "example-cluster"
  role_arn = aws_iam_role.example.arn

  vpc_config {
    subnet_ids         = ["subnet-12345678", "subnet-87654321"] # Replace with actual subnet IDs
    security_group_ids = ["sg-12345678"]                       # Replace with actual security group ID
  }
}

# Define the EKS access entry
resource "aws_eks_access_entry" "example" {
  cluster_name      = aws_eks_cluster.example.name
  principal_arn     = aws_iam_role.example.arn
  kubernetes_groups = ["system:masters", "developers"]
  type              = "STANDARD"
}