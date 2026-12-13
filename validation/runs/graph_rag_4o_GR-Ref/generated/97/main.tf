provider "aws" {
  region = "us-west-2"
}

# IAM Role for EKS Cluster
resource "aws_iam_role" "eks_cluster_role" {
  name = "eks-cluster-role"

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

# Attach necessary policies to the IAM Role
resource "aws_iam_role_policy_attachment" "eks_cluster_policy" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
  role       = aws_iam_role.eks_cluster_role.name
}

resource "aws_iam_role_policy_attachment" "eks_service_policy" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSVPCResourceController"
  role       = aws_iam_role.eks_cluster_role.name
}

# EKS Cluster
resource "aws_eks_cluster" "example" {
  name     = "example"
  role_arn = aws_iam_role.eks_cluster_role.arn

  vpc_config {
    subnet_ids = [
      "subnet-12345678", # Replace with actual subnet IDs
      "subnet-87654321"
    ]
  }

  version = "1.24" # Specify the Kubernetes version
}

# OIDC Identity Provider Configuration
resource "aws_eks_identity_provider_config" "oidc" {
  cluster_name = aws_eks_cluster.example.name

  oidc {
    client_id                     = "my-client-id"
    identity_provider_config_name = "example-oidc-config"
    issuer_url                    = "https://oidc.example.com"
  }

  tags = {
    Environment = "Production"
  }
}