provider "aws" {
  region = "us-west-2"
}

resource "aws_eks_cluster" "example" {
  name     = "example"
  role_arn = aws_iam_role.eks_cluster_role.arn

  vpc_config {
    subnet_ids = [aws_subnet.example_subnet.id]
  }
}

resource "aws_iam_role" "eks_cluster_role" {
  name               = "example-eks-cluster-role"
  assume_role_policy = data.aws_iam_policy_document.eks_assume_role_policy.json
}

data "aws_iam_policy_document" "eks_assume_role_policy" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["eks.amazonaws.com"]
    }
  }
}

resource "aws_eks_cluster_auth" "example" {
  cluster_name = aws_eks_cluster.example.name

  depends_on = [aws_eks_cluster.example]
}

resource "kubernetes_cluster_role_binding" "example" {
  metadata {
    name      = "example-binding"
    namespace = "kube-system"
  }

  role_ref {
    api_group = "rbac.authorization.k8s.io"
    kind      = "ClusterRole"
    name      = "view"
  }

  subject {
    kind      = "User"
    name      = "example-user"
    api_group = "rbac.authorization.k8s.io"
  }
}