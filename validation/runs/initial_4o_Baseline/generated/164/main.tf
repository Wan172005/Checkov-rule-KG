provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_role" "kinesis_role" {
  name = "kinesis_dynamodb_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "kinesis.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_policy" "kinesis_policy" {
  name        = "kinesis_dynamodb_access_policy"
  description = "Kinesis policy for accessing DynamoDB"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "dynamodb:PutItem",
          "dynamodb:UpdateItem",
          "dynamodb:BatchWriteItem"
        ]
        Effect   = "Allow"
        Resource = "arn:aws:dynamodb:us-east-1:123456789012:table/YourDynamoDBTableName"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "kinesis_policy_attachment" {
  policy_arn = aws_iam_policy.kinesis_policy.arn
  role       = aws_iam_role.kinesis_role.name
}

resource "aws_kinesis_stream" "dynamodb_stream" {
  name        = "dynamodb-stream"
  shard_count = 1

  retention_period = 24
  delivery_stream_type = "direct_put"

  tags = {
    Name = "DynamoDB Stream"
  }
}

resource "aws_kinesis_firehose_delivery_stream" "dynamodb_firehose" {
  name        = "dynamodb-firehose"
  destination = "kinesis_stream"

  kinesis_stream {
    role_arn      = aws_iam_role.kinesis_role.arn
    stream_name   = aws_kinesis_stream.dynamodb_stream.name
  }
}