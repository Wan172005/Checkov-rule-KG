terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-west-2"
}

resource "aws_kinesis_video_stream" "basic" {
  name                    = "basic-kinesis-video-stream"
  device_name             = "example-device"
  media_type              = "video/h264"
  data_retention_in_hours = 24

  tags = {
    Environment = "development"
    Project     = "KinesisVideoStream"
  }
}