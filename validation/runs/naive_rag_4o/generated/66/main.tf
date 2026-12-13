provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_role" "firehose_role" {
  name = "firehose_delivery_stream_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Effect    = "Allow"
        Principal = {
          Service = "firehose.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_policy" "firehose_policy" {
  name        = "firehose_delivery_stream_policy"
  description = "Policy for Kinesis Firehose to write to HTTP endpoint"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action   = [
          "firehose:PutRecord",
          "firehose:PutRecordBatch"
        ]
        Effect   = "Allow"
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "firehose_policy_attachment" {
  role       = aws_iam_role.firehose_role.name
  policy_arn = aws_iam_policy.firehose_policy.arn
}

resource "aws_kinesis_firehose_delivery_stream" "http_endpoint_stream" {
  name        = "http-endpoint-delivery-stream"
  destination = "http_endpoint"

  http_endpoint_configuration {
    url            = "https://example.newrelic.com/v1/data" # Replace with your actual HTTP endpoint
    access_key     = "your-access-key"                     # Replace with your actual access key
    buffering_size = 5                                     # Buffering size in MB
    buffering_interval = 300                               # Buffering interval in seconds

    role_arn = aws_iam_role.firehose_role.arn
  }
}