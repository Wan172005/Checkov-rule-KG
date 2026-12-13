provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_group" "example_group" {
  name = "example_group"
}

resource "aws_iam_policy" "example_policy" {
  name        = "example_policy"
  description = "My example policy"
  policy      = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = "s3:*"
        Resource = "*"
      },
    ]
  })
}

resource "aws_iam_policy_attachment" "example_attachment" {
  name       = "example_attachment"
  policy_arn = aws_iam_policy.example_policy.arn
  groups     = [aws_iam_group.example_group.name]
}