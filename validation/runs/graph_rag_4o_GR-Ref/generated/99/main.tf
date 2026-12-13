provider "aws" {
  region = "us-east-1"
}

# IAM Policy Document for EKS Pods
data "aws_iam_policy_document" "example" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["pods.eks.amazonaws.com"]
    }

    actions = [
      "sts:AssumeRole",
      "sts:TagSession"
    ]
  }
}

# IAM Role for EKS Pods
resource "aws_iam_role" "example" {
  name               = "eks-pod-identity-example"
  assume_role_policy = data.aws_iam_policy_document.example.json
}

# Attach S3 Read-Only Policy to IAM Role
resource "aws_iam_role_policy_attachment" "example_s3" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonS3ReadOnlyAccess"
  role       = aws_iam_role.example.name
}

# EKS Cluster (Referenced Resource)
resource "aws_eks_cluster" "example" {
  name = "example"

  role_arn = aws_iam_role.cluster.arn
  version  = "1.24"

  vpc_config {
    subnet_ids = [
      aws_subnet.example1.id,
      aws_subnet.example2.id
    ]
  }
}

# Subnets for EKS Cluster
resource "aws_subnet" "example1" {
  vpc_id     = aws_vpc.example.id
  cidr_block = "10.0.1.0/24"
}

resource "aws_subnet" "example2" {
  vpc_id     = aws_vpc.example.id
  cidr_block = "10.0.2.0/24"
}

# VPC for EKS Cluster
resource "aws_vpc" "example" {
  cidr_block = "10.0.0.0/16"
}

# EKS Pod Identity Association
resource "aws_eks_pod_identity_association" "example" {
  cluster_name    = aws_eks_cluster.example.name
  namespace       = "example-namespace"
  service_account = "example-service-account"
  role_arn        = aws_iam_role.example.arn
}