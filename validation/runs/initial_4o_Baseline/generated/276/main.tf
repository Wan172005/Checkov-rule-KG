provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "log_bucket" {
  bucket = "my-log-bucket-12345678"
  acl    = "private"
}

resource "aws_sns_topic" "log_notification_topic" {
  name = "log-notification-topic"
}

resource "aws_s3_bucket_notification" "log_notification" {
  bucket = aws_s3_bucket.log_bucket.id

  notification {
    events = ["s3:ObjectCreated:*"]

    filter_prefix = "
    filter_suffix = ".log"

    sns_topic_arn = aws_sns_topic.log_notification_topic.arn
  }
}

output "bucket_name" {
  value = aws_s3_bucket.log_bucket.bucket
}

output "sns_topic_arn" {
  value = aws_sns_topic.log_notification_topic.arn
}