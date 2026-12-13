provider "aws" {
  region = "us-west-2"
}

data "aws_iam_policy_document" "example" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["eks.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "example" {
  name               = "example"
  assume_role_policy = data.aws_iam_policy_document.example.json
}

resource "aws_iam_policy" "s3_read_only" {
  name        = "s3_read_only"
  description = "A policy for S3 read-only access"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:ListBucket"
        ]
        Resource = ["*"]
      },
    ]
  })
}

resource "aws_iam_role_policy_attachment" "example_s3_read_only" {
  policy_arn = aws_iam_policy.s3_read_only.arn
  role       = aws_iam_role.example.name
}

resource "kubernetes_namespace" "example" {
  metadata {
    name = "example"
  }
}

resource "kubernetes_service_account" "example" {
  metadata {
    name      = "example-sa"
    namespace = kubernetes_namespace.example.metadata[0].name
  }
}

resource "eks_pod_identity_mapping" "example" {
  cluster_name   = "example"
  service_account = kubernetes_service_account.example.metadata[0].name
  namespace      = kubernetes_namespace.example.metadata[0].name
  role_arn       = aws_iam_role.example.arn
}