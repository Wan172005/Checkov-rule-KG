provider "aws" {
  region = "us-west-2"
}

resource "aws_iam_role" "eks_fargate_role" {
  name               = "eks-fargate-profile-example"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "eks-fargate-pods.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}

resource "aws_iam_policy_attachment" "eks_fargate_attachment" {
  name       = "eks-fargate-policy-attachment"
  roles      = [aws_iam_role.eks_fargate_role.name]
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKS_FargatePodExecutionRolePolicy"
}