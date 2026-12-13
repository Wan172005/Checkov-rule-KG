# Define provider
provider "aws" {
  region = "us-east-1"
}

# Define variable for cluster name
variable "cluster_name" {
  description = "Name of the EKS cluster"
  type        = string
  default     = "my-eks-cluster"
}

# IAM Role for EKS Cluster
resource "aws_iam_role" "eks_cluster_role" {
  name = "${var.cluster_name}-eks-cluster-role"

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

# Attach necessary policies to the IAM role
resource "aws_iam_role_policy_attachment" "eks_cluster_policy" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
  role       = aws_iam_role.eks_cluster_role.name
}

resource "aws_iam_role_policy_attachment" "eks_service_policy" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSVPCResourceController"
  role       = aws_iam_role.eks_cluster_role.name
}

# Create an EKS Cluster
resource "aws_eks_cluster" "eks_cluster" {
  name     = var.cluster_name
  role_arn = aws_iam_role.eks_cluster_role.arn

  vpc_config {
    subnet_ids = [
      "subnet-0123456789abcdef0", # Replace with actual subnet IDs
      "subnet-0fedcba9876543210"
    ]
  }

  # Ensure IAM role policies are created before the cluster
  depends_on = [
    aws_iam_role_policy_attachment.eks_cluster_policy,
    aws_iam_role_policy_attachment.eks_service_policy
  ]

  # Local-exec provisioner to configure kubectl after cluster creation
  provisioner "local-exec" {
    command = <<EOT
      aws eks update-kubeconfig --region ${var.cluster_name} --name ${var.cluster_name}
    EOT
  }

  # Local-exec provisioner to clean up kubectl configuration on cluster destruction
  provisioner "local-exec" {
    when    = destroy
    command = <<EOT
      kubectl config delete-cluster ${var.cluster_name}
      kubectl config delete-context ${var.cluster_name}
    EOT
  }
}