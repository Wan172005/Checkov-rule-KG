provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_role" "example" {
  name = "example"

  assume_role_policy = jsonencode({
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "eks-fargate-pods.amazonaws.com"
      }
    }]
    Version = "2012-10-17"
  })
}

resource "aws_iam_role_policy_attachment" "example_policy_attachment" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSFargatePodExecutionRolePolicy"
  role       = aws_iam_role.example.name
}

resource "aws_eks_fargate_profile" "example_profile" {
  cluster_name           = "example"
  fargate_profile_name   = "example-profile"
  pod_execution_role_arn = aws_iam_role.example.arn
  subnet_ids             = ["subnet-12345678", "subnet-87654321"] # Replace with actual subnet IDs

  selector {
    namespace = "example"
  }
}