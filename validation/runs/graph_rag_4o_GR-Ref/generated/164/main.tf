provider "aws" {
  region = "us-east-1"
}

# Create a DynamoDB table
resource "aws_dynamodb_table" "example" {
  name             = "example_table"
  hash_key         = "id"
  billing_mode     = "PAY_PER_REQUEST"
  stream_enabled   = true
  stream_view_type = "NEW_AND_OLD_IMAGES"

  attribute {
    name = "id"
    type = "S"
  }

  tags = {
    Environment = "Production"
  }
}

# Create a Kinesis data stream
resource "aws_kinesis_stream" "example" {
  name        = "example_kinesis_stream"
  shard_count = 1

  tags = {
    Environment = "Production"
  }
}

# Create an IAM Role for DynamoDB to access the Kinesis stream
data "aws_iam_policy_document" "dynamodb_to_kinesis" {
  statement {
    actions = [
      "kinesis:DescribeStream",
      "kinesis:PutRecord",
      "kinesis:PutRecords"
    ]

    resources = [
      aws_kinesis_stream.example.arn
    ]

    principals {
      type        = "Service"
      identifiers = ["dynamodb.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "dynamodb_to_kinesis" {
  name               = "dynamodb-to-kinesis-role"
  assume_role_policy = data.aws_iam_policy_document.dynamodb_to_kinesis.json

  tags = {
    Environment = "Production"
  }
}

# Attach the IAM Role to the Kinesis stream
resource "aws_iam_role_policy" "dynamodb_to_kinesis_policy" {
  name   = "dynamodb-to-kinesis-policy"
  role   = aws_iam_role.dynamodb_to_kinesis.id
  policy = data.aws_iam_policy_document.dynamodb_to_kinesis.json
}

# Create the Kinesis Streaming Destination
resource "aws_dynamodb_kinesis_streaming_destination" "example" {
  stream_arn = aws_kinesis_stream.example.arn
  table_name = aws_dynamodb_table.example.name
}