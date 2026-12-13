provider "aws" {
  region = "us-west-2"
}

provider "kubernetes" {
  host                   = data.aws_eks_cluster.example.endpoint
  cluster_ca_certificate = base64decode(data.aws_eks_cluster.example.certificate_authority[0].data)
  token                  = data.aws_eks_cluster_auth.example.token
}

resource "aws_iam_role" "fargate_profile_role" {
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

resource "aws_iam_role_policy_attachment" "fargate_policy_attachment" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSFargatePodExecutionRolePolicy"
  role       = aws_iam_role.fargate_profile_role.name
}

data "aws_eks_cluster" "example" {
  name = "example-cluster"
}

data "aws_eks_cluster_auth" "example" {
  name = data.aws_eks_cluster.example.name
}

resource "aws_eks_fargate_profile" "kube_system" {
  cluster_name          = data.aws_eks_cluster.example.name
  fargate_profile_name  = "kube-system-profile"
  pod_execution_role_arn = aws_iam_role.fargate_profile_role.arn

  subnet_ids = [
    aws_subnet.az1.id,
    aws_subnet.az2.id,
    aws_subnet.az3.id,
  ]

  selector {
    namespace = "kube-system"
  }
}

resource "null_resource" "patch_coredns" {
  provisioner "local-exec" {
    command = <<EOT
      kubectl patch deployment coredns \
        -n kube-system \
        --type json \
        -p '[{"op": "add", "path": "/spec/template/spec/tolerations", "value": [{"key": "node.kubernetes.io/network-unavailable", "operator": "Exists", "effect": "NoSchedule"}]}]'
    EOT

    environment = {
      KUBECONFIG = "${path.module}/kubeconfig"
    }
  }

  depends_on = [
    aws_eks_fargate_profile.kube_system
  ]
}

resource "aws_subnet" "az1" {
  vpc_id            = "vpc-123456"
  cidr_block        = "10.0.1.0/24"
  availability_zone = "us-west-2a"
  tags = {
    "kubernetes.io/cluster/example-cluster" = "shared"
  }
}

resource "aws_subnet" "az2" {
  vpc_id            = "vpc-123456"
  cidr_block        = "10.0.2.0/24"
  availability_zone = "us-west-2b"
  tags = {
    "kubernetes.io/cluster/example-cluster" = "shared"
  }
}

resource "aws_subnet" "az3" {
  vpc_id            = "vpc-123456"
  cidr_block        = "10.0.3.0/24"
  availability_zone = "us-west-2c"
  tags = {
    "kubernetes.io/cluster/example-cluster" = "shared"
  }
}