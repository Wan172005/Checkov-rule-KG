provider "aws" {
  region = "us-east-1"
}

# Create an S3 bucket
resource "aws_s3_bucket" "example" {
  bucket = "example-log-bucket"
  acl    = "private"

  tags = {
    Name        = "ExampleLogBucket"
    Environment = "Dev"
  }
}

# Create an SNS topic
resource "aws_sns_topic" "log_notifications" {
  name = "log-notifications-topic"
}

# Configure S3 bucket notifications to send to the SNS topic
resource "aws_s3_bucket_notification" "example" {
  bucket = aws_s3_bucket.example.id

  topic {
    topic_arn     = aws_sns_topic.log_notifications.arn
    events        = ["s3:ObjectCreated:*"]
    filter_suffix = ".log"
  }
}