provider "aws" {
  region = "us-west-2"
}

resource "aws_eks_cluster" "example" {
  name     = "example-cluster"
  role_arn = aws_iam_role.eks_role.arn

  vpc_config {
    subnet_ids = aws_subnet.example.*.id
  }
}

resource "aws_iam_role" "eks_role" {
  name = "example_eks_role"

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

resource "aws_eks_cluster_auth" "example" {
  cluster_name = aws_eks_cluster.example.name
}

resource "aws_eks_cluster_policy" "example" {
  cluster_name = aws_eks_cluster.example.name
  access_policy_arn = "arn:aws:iam::123456789012:policy/example-access-policy"
  principal_arn = "arn:aws:iam::123456789012:role/example-principal"
  namespace = "example-namespace"
}

resource "aws_subnet" "example" {
  count             = 2
  vpc_id           = aws_vpc.example.id
  cidr_block       = "10.0.${count.index}.0/24"
}

resource "aws_vpc" "example" {
  cidr_block = "10.0.0.0/16"
}