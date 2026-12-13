provider "aws" {
  region = "us-east-1"
}

resource "aws_kinesis_video_stream" "basic" {
  name                    = "basic-kinesis-video-stream"
  data_retention_in_hours = 24

  tags = {
    Environment = "development"
    Project     = "kinesis-video-stream"
  }
}