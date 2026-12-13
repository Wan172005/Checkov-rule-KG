provider "aws" {
  region = "us-west-2"
}

resource "aws_iam_role" "eks_fargate_role" {
  name = "eks_fargate_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Principal = {
          Service = "eks-fargate.amazonaws.com"
        }
        Effect    = "Allow"
        Sid       = "
      },
    ]
  })
}

resource "aws_iam_role_policy_attachment" "eks_fargate_policy_attachment" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSFargatePodExecutionRolePolicy"
  role       = aws_iam_role.eks_fargate_role.name
}

data "aws_eks_cluster" "eks" {
  name = "my-cluster"
}

resource "aws_eks_fargate_profile" "fargate_profile" {
  cluster_name  = data.aws_eks_cluster.eks.name
  fargate_profile_name = "kube-system-profile"
  pod_execution_role_arn = aws_iam_role.eks_fargate_role.arn
  namespace = "kube-system"

  subnet_ids = [
    for subnet in data.aws_subnets.private.ids : subnet.id if subnet.tags["kubernetes.io/cluster/${data.aws_eks_cluster.eks.name}"] == "owned"
  ]
}

data "aws_subnets" "private" {
  filter {
    name   = "tag:kubernetes.io/cluster/${data.aws_eks_cluster.eks.name}"
    values = ["owned"]
  }
}

resource "null_resource" "patch_coredns" {
  provisioner "local-exec" {
    command = <<EOL
      kubectl patch deployment coredns -n kube-system --type='json' -p='[{"op": "replace", "path": "/spec/template/spec/containers/0/image", "value": "example/coredns:latest"}]' --kubeconfig <(aws eks --region ${var.region} update-kubeconfig --name ${data.aws_eks_cluster.eks.name} --alias eks)
    EOL
  }

  depends_on = [
    aws_eks_fargate_profile.fargate_profile
  ]
}

variable "region" {
  default = "us-west-2"
}