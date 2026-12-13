provider "aws" {
  region = "us-east-1"
}

resource "aws_kinesis_stream" "example" {
  name        = "example-stream"
  shard_count = 1

  retention_period = 24 # in hours
}

output "stream_arn" {
  value = aws_kinesis_stream.example.arn
}