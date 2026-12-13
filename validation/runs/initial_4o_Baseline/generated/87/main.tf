provider "aws" {
  region = "us-west-2"
}

variable "cluster_name" {
  description = "The name of the EKS cluster"
  type        = string
  default     = "my-eks-cluster"
}

resource "aws_iam_role" "eks_cluster_role" {
  name               = "${var.cluster_name}-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Principal = {
          Service = "eks.amazonaws.com"
        }
        Effect    = "Allow"
        Sid       = "
      },
    ]
  })
}

resource "aws_iam_policy_attachment" "eks_cluster_policy_attachment" {
  name       = "${var.cluster_name}-policy-attachment"
  roles      = [aws_iam_role.eks_cluster_role.name]
  
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
}

resource "aws_eks_cluster" "my_cluster" {
  name     = var.cluster_name
  role_arn = aws_iam_role.eks_cluster_role.arn

  vpc_config {
    subnet_ids = ["subnet-xxxxxxx", "subnet-yyyyyyy"] # Replace with actual subnet IDs
  }

  depends_on = [aws_iam_policy_attachment.eks_cluster_policy_attachment]

  provisioner "local-exec" {
    command = "aws eks update-kubeconfig --name ${self.name}"
  }
}

resource "null_resource" "destroy_kubectl_config" {
  depends_on = [aws_eks_cluster.my_cluster]

  provisioner "local-exec" {
    when    = destroy
    command = "aws eks delete-kubeconfig --name ${aws_eks_cluster.my_cluster.name}"
  }
}