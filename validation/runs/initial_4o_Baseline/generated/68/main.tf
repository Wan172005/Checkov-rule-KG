provider "aws" {
  region = "us-west-2"
}

resource "aws_kinesis_video_stream" "example" {
  name               = "example-video-stream"
  media_type        = "video/h264"
  data_retention_in_hours = 24

  tags = {
    Environment = "Dev"
  }
}