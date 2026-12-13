provider "aws" {
  region = "us-east-1"
}

# DynamoDB Table
resource "aws_dynamodb_table" "example" {
  name     = "example_table"
  hash_key = "id"

  attribute {
    name = "id"
    type = "S"
  }

  billing_mode = "PAY_PER_REQUEST"
}

# Kinesis Data Stream
resource "aws_kinesis_stream" "example" {
  name        = "example_stream"
  shard_count = 1
}

# IAM Role for DynamoDB to access Kinesis
resource "aws_iam_role" "dynamodb_to_kinesis" {
  name = "dynamodb-to-kinesis-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "dynamodb.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}

# IAM Policy for the Role
resource "aws_iam_policy" "dynamodb_to_kinesis_policy" {
  name        = "dynamodb-to-kinesis-policy"
  description = "Policy to allow DynamoDB to write to Kinesis stream"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = [
          "kinesis:DescribeStream",
          "kinesis:PutRecord",
          "kinesis:PutRecords"
        ]
        Resource = aws_kinesis_stream.example.arn
      }
    ]
  })
}

# Attach Policy to Role
resource "aws_iam_role_policy_attachment" "dynamodb_to_kinesis_attachment" {
  role       = aws_iam_role.dynamodb_to_kinesis.name
  policy_arn = aws_iam_policy.dynamodb_to_kinesis_policy.arn
}

# Kinesis Streaming Destination for DynamoDB
resource "aws_dynamodb_kinesis_streaming_destination" "example" {
  stream_arn = aws_kinesis_stream.example.arn
  table_name = aws_dynamodb_table.example.name

  depends_on = [aws_iam_role_policy_attachment.dynamodb_to_kinesis_attachment]
}