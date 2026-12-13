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
  data_retention_in_hours = 24
  media_type              = "video/h264"

  tags = {
    Environment = "production"
    Project     = "kinesis-video"
  }
}