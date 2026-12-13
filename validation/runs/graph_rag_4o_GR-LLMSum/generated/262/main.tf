provider "aws" {
  region = "us-east-1"
}

# Create an IAM group
resource "aws_iam_group" "example_group" {
  name = "example-group"
}

# Define a policy to attach to the group
data "aws_iam_policy_document" "example_policy" {
  statement {
    effect = "Allow"

    actions = [
      "s3:ListBucket",
      "s3:GetObject"
    ]

    resources = [
      "arn:aws:s3:::example-bucket",
      "arn:aws:s3:::example-bucket/*"
    ]
  }
}

resource "aws_iam_policy" "example_policy" {
  name        = "example-policy"
  description = "A policy to allow S3 read access to a specific bucket"
  policy      = data.aws_iam_policy_document.example_policy.json
}

# Attach the policy to the IAM group
resource "aws_iam_group_policy_attachment" "example_group_policy_attachment" {
  group      = aws_iam_group.example_group.name
  policy_arn = aws_iam_policy.example_policy.arn
}