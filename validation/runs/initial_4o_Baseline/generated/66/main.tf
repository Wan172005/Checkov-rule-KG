provider "aws" {
  region = "us-east-1"
}

# IAM role for Firehose to assume
resource "aws_iam_role" "firehose_role" {
  name               = "firehose_delivery_role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Effect    = "Allow"
        Principal = {
          Service = "firehose.amazonaws.com"
        }
      },
    ]
  })
}

resource "aws_iam_policy" "firehose_policy" {
  name        = "firehose_delivery_policy"
  description = "IAM policy for Kinesis Firehose to access resources"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "logs:PutLogEvents",
          "logs:CreateLogStream",
          "logs:CreateLogGroup",
        ]
        Resource = "*"
      },
      {
        Effect = "Allow"
        Action = [
          "s3:PutObject",
          "s3:GetObject",
          "s3:ListBucket",
        ]
        Resource = "*"
      },
    ]
  })
}

resource "aws_iam_role_policy_attachment" "firehose_attachment" {
  policy_arn = aws_iam_policy.firehose_policy.arn
  role       = aws_iam_role.firehose_role.name
}

resource "aws_kinesis_firehose_delivery_stream" "http_endpoint_stream" {
  name        = "http-endpoint-delivery-stream"
  destination = "http_endpoint"

  http_endpoint_configuration {
    url                   = "https://YOUR_NEW_RELIC_HTTP_ENDPOINT"
    buffering_interval    = 300
    buffering_size        = 5
    request_configuration {
      content_encoding = "UTF-8"
      data_format      = "JSON"
      retry_duration   = 300
    }
  }

  # Reference to the IAM role
  role_arn = aws_iam_role.firehose_role.arn
}