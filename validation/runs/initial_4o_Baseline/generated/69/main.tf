provider "aws" {
  region = "us-east-1"
}

resource "aws_kinesis_stream" "example" {
  name             = "example-stream"
  shard_count      = 1
  retention_period = 24
}

resource "aws_iam_role" "kinesis_consumer_role" {
  name = "kinesis-consumer-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Principal = {
          Service = "kinesis.amazonaws.com"
        }
        Effect = "Allow"
        Sid    = "
      },
    ]
  })
}

resource "aws_kinesis_consumer" "example_consumer" {
  stream_arn = aws_kinesis_stream.example.arn
  name       = "example-consumer"
  role_arn   = aws_iam_role.kinesis_consumer_role.arn
}