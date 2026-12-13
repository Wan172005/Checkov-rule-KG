# Provider Configuration
provider "aws" {
  region = var.aws_region
}

# Variables
variable "aws_region" {
  default = "us-west-2"
}

variable "cluster_name" {
  default = "eks-cluster-1"
}

variable "cluster_version" {
  default = "1.27"
}

variable "private_subnet_ids" {
  default = ["subnet-0a1234567890abcdef", "subnet-0b1234567890abcdef"]
}

variable "public_subnet_ids" {
  default = ["subnet-0c1234567890abcdef", "subnet-0d1234567890abcdef"]
}

# IAM Role for EKS Cluster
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

# Attach AmazonEKSClusterPolicy to IAM Role
resource "aws_iam_role_policy_attachment" "eks_cluster_policy_attachment" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
  role       = aws_iam_role.eks_cluster_role.name
}

# AWS EKS Cluster
resource "aws_eks_cluster" "eks_cluster" {
  name     = var.cluster_name
  role_arn = aws_iam_role.eks_cluster_role.arn
  version  = var.cluster_version

  vpc_config {
    subnet_ids = concat(var.private_subnet_ids, var.public_subnet_ids)
    endpoint_private_access = true
    endpoint_public_access  = true
  }

  # Ensure IAM Role permissions are created before the EKS Cluster
  depends_on = [
    aws_iam_role_policy_attachment.eks_cluster_policy_attachment
  ]
}