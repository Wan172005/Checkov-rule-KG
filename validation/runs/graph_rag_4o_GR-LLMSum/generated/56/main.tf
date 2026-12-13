# Configure the AWS provider
provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

# Create a basic Amazon Kinesis stream
resource "aws_kinesis_stream" "basic_stream" {
  name             = "basic-kinesis-stream"
  shard_count      = 1
  retention_period = 48 # Retain data for 48 hours

  # Optional: Enable shard-level metrics
  shard_level_metrics = [
    "IncomingBytes",
    "OutgoingBytes",
  ]

  # Specify the stream mode
  stream_mode_details {
    stream_mode = "PROVISIONED"
  }

  # Add tags for better organization
  tags = {
    Environment = "Development"
    Project     = "KinesisDemo"
  }
}