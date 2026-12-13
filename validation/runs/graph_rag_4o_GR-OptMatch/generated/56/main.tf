provider "aws" {
  region = "us-east-1"
}

resource "aws_kinesis_stream" "basic_stream" {
  name             = "basic-kinesis-stream"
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
    Environment = "development"
    Project     = "kinesis-basic"
  }
}