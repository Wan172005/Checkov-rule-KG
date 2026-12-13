provider "aws" {
  region = "us-east-1"
}

# Create a DynamoDB table
resource "aws_dynamodb_table" "example" {
  name     = "example_table"
  hash_key = "id"

  attribute {
    name = "id"
    type = "S"
  }

  billing_mode = "PAY_PER_REQUEST"
}

# Create a Kinesis data stream
resource "aws_kinesis_stream" "example" {
  name        = "example_stream"
  shard_count = 1
}

# Create an IAM role for DynamoDB to access the Kinesis stream
resource "aws_iam_role" "dynamodb_to_kinesis" {
  name = "dynamodb-to-kinesis-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "dynamodb.amazonaws.com"
        }
      }
    ]
  })
}

# Attach a policy to the IAM role to allow access to the Kinesis stream
resource "aws_iam_policy" "dynamodb_to_kinesis_policy" {
  name = "dynamodb-to-kinesis-policy"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "kinesis:DescribeStream",
          "kinesis:PutRecord",
          "kinesis:PutRecords"
        ]
        Effect   = "Allow"
        Resource = aws_kinesis_stream.example.arn
      }
    ]
  })
}

# Attach the policy to the IAM role
resource "aws_iam_role_policy_attachment" "dynamodb_to_kinesis_attachment" {
  role       = aws_iam_role.dynamodb_to_kinesis.name
  policy_arn = aws_iam_policy.dynamodb_to_kinesis_policy.arn
}

# Enable Kinesis streaming destination for the DynamoDB table
resource "aws_dynamodb_kinesis_streaming_destination" "example" {
  stream_arn = aws_kinesis_stream.example.arn
  table_name = aws_dynamodb_table.example.name
}