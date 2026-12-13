provider "aws" {
  region = "us-west-2" # You can change this to your desired region
}

variable "cluster_name" {
  description = "The name of the EKS cluster"
  type        = string
  default     = "eks-cluster-1"
}

variable "cluster_version" {
  description = "The Kubernetes version for the EKS cluster"
  type        = string
  default     = "1.21" # Change to your desired version
}

variable "vpc_id" {
  description = "The VPC ID where the EKS cluster will be created"
  type        = string
  default     = "vpc-0123456789abcdef0" # Change to your desired VPC ID
}

variable "private_subnet_ids" {
  description = "The private subnet IDs for the EKS cluster"
  type        = list(string)
  default     = ["subnet-0123456789abcdef0", "subnet-0fedcba9876543210"] # Change to your desired private subnet IDs
}

variable "public_subnet_ids" {
  description = "The public subnet IDs for the EKS cluster"
  type        = list(string)
  default     = ["subnet-0abc1234def567890", "subnet-0fedcba9876543210"] # Change to your desired public subnet IDs
}

resource "aws_iam_role" "eks_role" {
  name               = "eks-cluster-1"
  assume_role_policy = jsonencode(
    {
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
    }
  )
}

resource "aws_iam_role_policy_attachment" "eks_cluster_policy_attachment" {
  role       = aws_iam_role.eks_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
}

resource "aws_eks_cluster" "eks" {
  name           = var.cluster_name
  role_arn      = aws_iam_role.eks_role.arn
  version       = var.cluster_version

  vpc_config {
    subnet_ids = var.private_subnet_ids

    endpoint_public_access = true
    endpoint_private_access = false
  }

  depends_on = [aws_iam_role_policy_attachment.eks_cluster_policy_attachment]
}