provider "aws" {
  region = "us-west-2"
}

resource "aws_iam_group" "example_group" {
  name = "example_group"
}

resource "aws_iam_policy" "example_policy" {
  name        = "example_policy"
  description = "A basic example policy"
  policy      = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = "s3:ListBucket"
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_group_policy_attachment" "example_attachment" {
  group      = aws_iam_group.example_group.name
  policy_arn = aws_iam_policy.example_policy.arn
}