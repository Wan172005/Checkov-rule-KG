provider "aws" {
  region = "us-east-1"
}

resource "aws_dynamodb_table" "example" {
  name     = "example_table"
  hash_key = "id"

  attribute {
    name = "id"
    type = "S"
  }

  billing_mode = "PAY_PER_REQUEST"
}

resource "aws_kinesis_stream" "example" {
  name        = "example_stream"
  shard_count = 1
}

resource "aws_iam_role" "dynamodb_to_kinesis" {
  name = "dynamodb-to-kinesis-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Effect    = "Allow"
        Principal = {
          Service = "dynamodb.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_policy" "dynamodb_to_kinesis_policy" {
  name        = "dynamodb-to-kinesis-policy"
  description = "Policy to allow DynamoDB to write to Kinesis stream"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action   = [
          "kinesis:PutRecord",
          "kinesis:PutRecords"
        ]
        Effect   = "Allow"
        Resource = aws_kinesis_stream.example.arn
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "dynamodb_to_kinesis_attachment" {
  role       = aws_iam_role.dynamodb_to_kinesis.name
  policy_arn = aws_iam_policy.dynamodb_to_kinesis_policy.arn
}

resource "aws_dynamodb_kinesis_streaming_destination" "example" {
  stream_arn = aws_kinesis_stream.example.arn
  table_name = aws_dynamodb_table.example.name
}