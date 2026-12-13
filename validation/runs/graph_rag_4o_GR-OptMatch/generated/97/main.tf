provider "aws" {
  region = "us-east-1"
}

resource "aws_eks_cluster" "example" {
  name     = "example"
  role_arn = aws_iam_role.eks_cluster_role.arn

  vpc_config {
    subnet_ids = ["subnet-12345678", "subnet-87654321"]
  }
}

data "aws_iam_policy_document" "eks_assume_role_policy" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["eks.amazonaws.com"]
    }

    actions = ["sts:AssumeRole"]
  }
}

resource "aws_iam_role" "eks_cluster_role" {
  name               = "eks-cluster-role"
  assume_role_policy = data.aws_iam_policy_document.eks_assume_role_policy.json
}

resource "aws_eks_identity_provider_config" "oidc_provider" {
  cluster_name = aws_eks_cluster.example.name

  oidc {
    client_id                     = "my-client-id"
    identity_provider_config_name = "example-oidc-provider"
    issuer_url                    = "https://oidc.example.com"
  }

  tags = {
    Environment = "Production"
    Team        = "DevOps"
  }
}