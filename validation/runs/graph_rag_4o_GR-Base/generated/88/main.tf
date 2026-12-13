provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

variable "cluster_name" {
  default = "eks-cluster-1" # Default cluster name
}

variable "cluster_version" {
  default = "1.27" # Default Kubernetes version
}

variable "private_subnet_ids" {
  default = ["subnet-0a1b2c3d4e5f67890", "subnet-0b1c2d3e4f5g67891"] # Replace with actual private subnet IDs
}

variable "public_subnet_ids" {
  default = ["subnet-0c1d2e3f4g5h67892", "subnet-0d1e2f3g4h5i67893"] # Replace with actual public subnet IDs
}

resource "aws_iam_role" "eks_cluster_role" {
  name = "eks-cluster-1"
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

resource "aws_iam_role_policy_attachment" "eks_cluster_policy_attachment" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
  role       = aws_iam_role.eks_cluster_role.name
}

resource "aws_eks_cluster" "eks_cluster" {
  name     = var.cluster_name
  role_arn = aws_iam_role.eks_cluster_role.arn
  version  = var.cluster_version

  vpc_config {
    subnet_ids = concat(var.private_subnet_ids, var.public_subnet_ids)
  }

  depends_on = [
    aws_iam_role_policy_attachment.eks_cluster_policy_attachment
  ]
}