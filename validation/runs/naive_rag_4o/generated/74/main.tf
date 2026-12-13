provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_role" "kendra_data_source_role" {
  name = "kendra-data-source-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "kendra.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}

resource "aws_iam_policy" "kendra_data_source_policy" {
  name        = "kendra-data-source-policy"
  description = "Policy for Kendra Data Source to access required resources"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = [
          "s3:GetObject",
          "s3:ListBucket",
          "secretsmanager:GetSecretValue"
        ]
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "kendra_data_source_policy_attachment" {
  role       = aws_iam_role.kendra_data_source_role.name
  policy_arn = aws_iam_policy.kendra_data_source_policy.arn
}

resource "aws_kendra_data_source" "example" {
  name        = "example-kendra-data-source"
  index_id    = "your-kendra-index-id" # Replace with your Kendra index ID
  type        = "WEBCRAWLER"
  role_arn    = aws_iam_role.kendra_data_source_role.arn

  configuration {
    template_configuration {
      proxy_configuration {
        credentials = "arn:aws:secretsmanager:us-east-1:123456789012:secret:my-proxy-credentials" # Replace with your secret ARN
        host        = "proxy.example.com"
        port        = 443
      }
    }
  }

  description = "Kendra Data Source with Proxy Configuration"
  language_code = "en"
  schedule      = "cron(0 12 * * ? *)" # Daily at 12:00 UTC
}