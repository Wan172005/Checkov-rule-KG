provider "aws" {
  region = "us-east-1"
}

resource "aws_kinesis_stream" "basic_stream" {
  name             = "basic-kinesis-stream"
  shard_count      = 1
  retention_period = 24

  tags = {
    Environment = "development"
    Project     = "kinesis-basic"
  }
}