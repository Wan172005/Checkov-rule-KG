# Provider Configuration
provider "aws" {
  region = "us-east-1"
}

# Kinesis Stream Resource
resource "aws_kinesis_stream" "example_stream" {
  name             = "example-stream"
  shard_count      = 1
  retention_period = 48

  shard_level_metrics = [
    "IncomingBytes",
    "OutgoingBytes",
  ]

  stream_mode_details {
    stream_mode = "PROVISIONED"
  }

  tags = {
    Environment = "production"
  }
}

# Kinesis Stream Consumer Resource
resource "aws_kinesis_stream_consumer" "example_consumer" {
  name       = "example-consumer"
  stream_arn = aws_kinesis_stream.example_stream.arn
}