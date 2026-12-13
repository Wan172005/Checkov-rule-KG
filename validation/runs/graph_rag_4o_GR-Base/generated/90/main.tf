provider "aws" {
  region = "us-west-2"
}

provider "kubernetes" {
  host                   = data.aws_eks_cluster.example.endpoint
  cluster_ca_certificate = base64decode(data.aws_eks_cluster.example.certificate_authority[0].data)
  token                  = data.aws_eks_cluster_auth.example.token
}

data "aws_eks_cluster" "example" {
  name = "example-eks-cluster"
}

data "aws_eks_cluster_auth" "example" {
  name = data.aws_eks_cluster.example.name
}

resource "aws_iam_role" "fargate_profile" {
  name = "eks-fargate-profile-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "eks-fargate-pods.amazonaws.com"
        }
      },
    ]
  })
}

resource "aws_iam_role_policy_attachment" "fargate_pod_execution_policy" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSFargatePodExecutionRolePolicy"
  role       = aws_iam_role.fargate_profile.name
}

resource "aws_eks_fargate_profile" "kube_system" {
  cluster_name          = data.aws_eks_cluster.example.name
  fargate_profile_name  = "kube-system-profile"
  pod_execution_role_arn = aws_iam_role.fargate_profile.arn

  subnet_ids = [
    aws_subnet.subnet1.id,
    aws_subnet.subnet2.id
  ]

  selector {
    namespace = "kube-system"
  }
}

resource "aws_subnet" "subnet1" {
  vpc_id     = "vpc-12345678"
  cidr_block = "10.0.1.0/24"
  tags = {
    "kubernetes.io/cluster/example-eks-cluster" = "shared"
  }
}

resource "aws_subnet" "subnet2" {
  vpc_id     = "vpc-12345678"
  cidr_block = "10.0.2.0/24"
  tags = {
    "kubernetes.io/cluster/example-eks-cluster" = "shared"
  }
}

resource "null_resource" "patch_coredns" {
  provisioner "local-exec" {
    command = <<EOT
      kubectl --server=${data.aws_eks_cluster.example.endpoint} \
              --certificate-authority=${data.aws_eks_cluster.example.certificate_authority[0].data} \
              --token=${data.aws_eks_cluster_auth.example.token} \
              patch deployment coredns -n kube-system --type=json \
              -p='[{"op": "add", "path": "/spec/template/spec/tolerations", "value": [{"key": "node.kubernetes.io/network-unavailable", "operator": "Exists", "effect": "NoSchedule"}]}]'
    EOT
  }
}