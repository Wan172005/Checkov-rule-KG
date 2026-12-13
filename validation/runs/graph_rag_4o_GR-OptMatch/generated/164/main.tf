provider "aws" {
  region = "us-east-1"
}

# IAM Role for Kinesis Stream Access
resource "aws_iam_role" "kinesis_stream_role" {
  name = "kinesis-stream-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Action    = "sts:AssumeRole",
        Effect    = "Allow",
        Principal = {
          Service = "kinesis.amazonaws.com"
        }
      }
    ]
  })
}

# IAM Policy for Kinesis Stream Access
resource "aws_iam_policy" "kinesis_stream_policy" {
  name        = "kinesis-stream-policy"
  description = "Policy to allow Kinesis Stream access to DynamoDB"

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Action   = [
          "dynamodb:DescribeTable",
          "dynamodb:ListStreams",
          "dynamodb:GetRecords",
          "dynamodb:GetShardIterator"
        ],
        Effect   = "Allow",
        Resource = "*"
      }
    ]
  })
}

# Attach Policy to Role
resource "aws_iam_role_policy_attachment" "kinesis_stream_policy_attachment" {
  role       = aws_iam_role.kinesis_stream_role.name
  policy_arn = aws_iam_policy.kinesis_stream_policy.arn
}

# DynamoDB Table
resource "aws_dynamodb_table" "example_table" {
  name     = "example-dynamodb-table"
  hash_key = "id"

  attribute {
    name = "id"
    type = "S"
  }

  billing_mode = "PAY_PER_REQUEST"
}

# Kinesis Stream
resource "aws_kinesis_stream" "example_stream" {
  name        = "example-kinesis-stream"
  shard_count = 1
}

# Kinesis Streaming Destination
resource "aws_dynamodb_kinesis_streaming_destination" "example_destination" {
  stream_arn = aws_kinesis_stream.example_stream.arn
  table_name = aws_dynamodb_table.example_table.name
}