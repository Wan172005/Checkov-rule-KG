provider "aws" {
  region = "us-east-1"
}

# Create an AWS Chime Voice Connector
resource "aws_chime_voice_connector" "default" {
  name               = "example-voice-connector"
  require_encryption = true
}

# Create an Amazon Kinesis Stream
resource "aws_kinesis_stream" "example" {
  name        = "example-kinesis-stream"
  shard_count = 1
}

# IAM Policy Document for the Role
data "aws_iam_policy_document" "assume_role" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["mediapipelines.chime.amazonaws.com"]
    }

    actions = ["sts:AssumeRole"]
  }
}

# IAM Role for Media Streaming
resource "aws_iam_role" "media_streaming_role" {
  name               = "media-streaming-role"
  assume_role_policy = data.aws_iam_policy_document.assume_role.json
}

# Attach Policy to IAM Role for Kinesis Access
resource "aws_iam_policy" "kinesis_access_policy" {
  name        = "kinesis-access-policy"
  description = "Policy to allow access to Kinesis stream"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = [
          "kinesis:PutRecord",
          "kinesis:PutRecords",
          "kinesis:DescribeStream",
          "kinesis:GetShardIterator",
          "kinesis:GetRecords"
        ]
        Resource = aws_kinesis_stream.example.arn
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "kinesis_access_attachment" {
  role       = aws_iam_role.media_streaming_role.name
  policy_arn = aws_iam_policy.kinesis_access_policy.arn
}

# Configure Media Streaming for the Voice Connector
resource "aws_chime_voice_connector_streaming" "default" {
  voice_connector_id             = aws_chime_voice_connector.default.id
  data_retention                 = 7
  disabled                       = false
  streaming_notification_targets = ["SQS"]

  media_insights_configuration {
    disabled          = false
    configuration_arn = aws_kinesis_stream.example.arn
  }
}