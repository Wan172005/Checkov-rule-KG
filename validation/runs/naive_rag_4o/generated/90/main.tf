provider "aws" {
  region = "us-east-1"
}

provider "kubernetes" {
  host                   = data.aws_eks_cluster.eks_cluster.endpoint
  cluster_ca_certificate = base64decode(data.aws_eks_cluster.eks_cluster.certificate_authority[0].data)
  token                  = data.aws_eks_cluster_auth.eks_auth.token
}

data "aws_eks_cluster" "eks_cluster" {
  name = var.eks_cluster_name
}

data "aws_eks_cluster_auth" "eks_auth" {
  name = var.eks_cluster_name
}

data "aws_subnet_ids" "private_subnets" {
  vpc_id = var.vpc_id
}

resource "aws_iam_role" "fargate_pod_execution_role" {
  name = "eks-fargate-pod-execution-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Effect    = "Allow"
        Principal = {
          Service = "eks-fargate-pods.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "fargate_policy_attachment" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSFargatePodExecutionRolePolicy"
  role       = aws_iam_role.fargate_pod_execution_role.name
}

resource "aws_eks_fargate_profile" "kube_system_fargate_profile" {
  cluster_name          = var.eks_cluster_name
  fargate_profile_name  = "kube-system-fargate-profile"
  pod_execution_role_arn = aws_iam_role.fargate_pod_execution_role.arn
  subnet_ids            = data.aws_subnet_ids.private_subnets.ids

  selector {
    namespace = "kube-system"
  }
}

resource "null_resource" "patch_coredns" {
  provisioner "local-exec" {
    command = <<EOT
      kubectl --server=${data.aws_eks_cluster.eks_cluster.endpoint} \
              --certificate-authority=${base64decode(data.aws_eks_cluster.eks_cluster.certificate_authority[0].data)} \
              --token=${data.aws_eks_cluster_auth.eks_auth.token} \
              patch deployment coredns -n kube-system --patch '{"spec": {"template": {"spec": {"nodeSelector": {"eks.amazonaws.com/fargate-profile": "kube-system-fargate-profile"}}}}}'
    EOT
  }
}

variable "eks_cluster_name" {
  default = "my-eks-cluster"
}

variable "vpc_id" {
  default = "vpc-12345678"
}