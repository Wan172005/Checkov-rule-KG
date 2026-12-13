provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_role" "kendra_role" {
  name = "kendra-role"

  assume_role_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Service": "kendra.amazonaws.com"
      },
      "Action": "sts:AssumeRole"
    }
  ]
}
EOF
}

resource "aws_iam_policy" "kendra_policy" {
  name        = "kendra-policy"
  description = "Policy for Kendra to access CloudWatch logs and metrics"

  policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "cloudwatch:PutMetricData",
        "logs:CreateLogGroup",
        "logs:CreateLogStream",
        "logs:PutLogEvents"
      ],
      "Resource": "*"
    }
  ]
}
EOF
}

resource "aws_iam_role_policy_attachment" "kendra_policy_attachment" {
  role       = aws_iam_role.kendra_role.name
  policy_arn = aws_iam_policy.kendra_policy.arn
}

resource "aws_kendra_index" "example" {
  name               = "example-kendra-index"
  description        = "Kendra index with user group resolution"
  edition            = "DEVELOPER_EDITION"
  role_arn           = aws_iam_role.kendra_role.arn
  user_context_policy = "ATTRIBUTE_FILTER"

  tags = {
    "Environment" = "Development"
    "Project"     = "KendraSetup"
  }
}