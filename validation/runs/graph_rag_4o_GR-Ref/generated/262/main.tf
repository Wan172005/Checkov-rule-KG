provider "aws" {
  region = "us-east-1"
}

# Define the IAM group
resource "aws_iam_group" "example_group" {
  name = "example-group"
  path = "/users/"
}

# Define the IAM policy
data "aws_iam_policy_document" "example_policy" {
  statement {
    effect    = "Allow"
    actions   = ["s3:ListBucket", "s3:GetObject"]
    resources = ["arn:aws:s3:::example-bucket", "arn:aws:s3:::example-bucket/*"]
  }
}

resource "aws_iam_policy" "example_policy" {
  name        = "example-policy"
  description = "Policy to allow S3 bucket access"
  policy      = data.aws_iam_policy_document.example_policy.json
}

# Attach the policy to the IAM group
resource "aws_iam_group_policy_attachment" "example_attachment" {
  group      = aws_iam_group.example_group.name
  policy_arn = aws_iam_policy.example_policy.arn
}