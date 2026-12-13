provider "aws" {
  region = "us-east-1"
}

resource "aws_kinesis_video_stream" "example" {
  name                    = "example-kinesis-video-stream"
  data_retention_in_hours = 24
  device_name             = "example-device"
  media_type              = "video/h264"

  tags = {
    Name        = "example-kinesis-video-stream"
    Environment = "production"
  }
}