provider "aws" {
  region = "us-east-1"
}

# Define the IAM policy document for assuming a role by EKS pods
resource "aws_iam_policy_document" "example" {
  statement {
    effect = "Allow"

    actions = [
      "sts:AssumeRole"
    ]

    principals {
      type        = "Service"
      identifiers = ["eks.amazonaws.com"]
    }
  }
}

# Create the IAM role using the above policy document
resource "aws_iam_role" "example" {
  name               = "example"
  assume_role_policy = aws_iam_policy_document.example.json
}

# Attach the S3 read-only access policy to the IAM role
resource "aws_iam_role_policy_attachment" "s3_read_only" {
  role       = aws_iam_role.example.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonS3ReadOnlyAccess"
}

# Define the EKS pod identity association
resource "aws_eks_pod_identity_association" "example" {
  cluster_name    = "example" # Replace with your EKS cluster name
  namespace       = "default" # Replace with your desired namespace
  service_account = "example-service-account" # Replace with your service account name
  role_arn        = aws_iam_role.example.arn
}