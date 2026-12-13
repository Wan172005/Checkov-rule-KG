provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "example_bucket" {
  bucket = "example-s3-bucket"
}

resource "aws_sns_topic" "example_topic" {
  name = "s3-log-notification-topic"
}

resource "aws_s3_bucket_notification" "example_notification" {
  bucket = aws_s3_bucket.example_bucket.id

  topic {
    topic_arn     = aws_sns_topic.example_topic.arn
    events        = ["s3:ObjectCreated:*"]
    filter_suffix = ".log"
  }
}