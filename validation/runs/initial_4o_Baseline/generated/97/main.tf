provider "aws" {
  region = "us-west-2"
}

resource "aws_eks_cluster" "example" {
  name     = "example"
  role_arn = aws_iam_role.eks_role.arn

  # Other required EKS configurations can be added here
}

resource "aws_iam_role" "eks_role" {
  name               = "eks_role"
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

resource "aws_eks_oidc_provider" "example" {
  cluster_name       = aws_eks_cluster.example.name
  identity_provider_config_name = "example-oidc"
  issuer_url         = "https://example.com/oidc"
  client_id          = "example-client-id"
}