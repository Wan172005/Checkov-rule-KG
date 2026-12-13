provider "aws" {
  region = "us-west-2"
}

resource "aws_kinesis_video_stream" "example" {
  name                    = "example-kinesis-video-stream"
  data_retention_in_hours = 24
  media_type              = "video/h264"

  tags = {
    Name = "example-kinesis-video-stream"
    Environment = "development"
  }
}