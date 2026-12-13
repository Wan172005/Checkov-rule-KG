provider "aws" {
  region = "us-east-1"
}

# Create an IAM group
resource "aws_iam_group" "example_group" {
  name = "example-group"
}

# Define a custom IAM policy
resource "aws_iam_policy" "example_policy" {
  name        = "example-policy"
  description = "An example policy for the IAM group"
  policy      = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = "s3:ListAllMyBuckets"
        Resource = "*"
      },
      {
        Effect   = "Allow"
        Action   = [
          "s3:GetObject",
          "s3:PutObject"
        ]
        Resource = "arn:aws:s3:::example-bucket/*"
      }
    ]
  })
}

# Attach the policy to the IAM group
resource "aws_iam_group_policy_attachment" "example_group_policy_attachment" {
  group      = aws_iam_group.example_group.name
  policy_arn = aws_iam_policy.example_policy.arn
}