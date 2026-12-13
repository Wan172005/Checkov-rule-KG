# Provider Configuration
provider "aws" {
  region = "us-east-1" # Specify your desired AWS region
}

# IAM Policy Document for EKS Pod Identity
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

# IAM Role for EKS Pod Identity
resource "aws_iam_role" "example" {
  name               = "eks-pod-identity-example"
  assume_role_policy = data.aws_iam_policy_document.example.json
}

# Attach AmazonS3ReadOnlyAccess Policy to the IAM Role
resource "aws_iam_role_policy_attachment" "example_s3" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonS3ReadOnlyAccess"
  role       = aws_iam_role.example.name
}

# EKS Pod Identity Association
resource "aws_eks_pod_identity_association" "example" {
  cluster_name    = "example"                # Replace with your EKS cluster name
  namespace       = "example-namespace"     # Replace with your Kubernetes namespace
  service_account = "example-sa"            # Replace with your Kubernetes service account name
  role_arn        = aws_iam_role.example.arn
}