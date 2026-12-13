# Configure the AWS provider
provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

# Create a Kinesis Stream
resource "aws_kinesis_stream" "example_stream" {
  name             = "example-stream"
  shard_count      = 1
  retention_period = 48 # Retain data for 48 hours

  tags = {
    Environment = "Development"
    Project     = "KinesisConsumerDemo"
  }
}

# Create a Kinesis Stream Consumer
resource "aws_kinesis_stream_consumer" "example_consumer" {
  name       = "example-consumer"
  stream_arn = aws_kinesis_stream.example_stream.arn
}