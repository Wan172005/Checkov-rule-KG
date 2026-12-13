provider "aws" {
  region = "us-east-1"
}

# Create the S3 bucket
resource "aws_s3_bucket" "example" {
  bucket = "my-example-bucket"
}

# Create the SNS topic
resource "aws_sns_topic" "example" {
  name = "s3-event-notification-topic"
}

# Configure S3 bucket notification to send events to the SNS topic
resource "aws_s3_bucket_notification" "example" {
  bucket = aws_s3_bucket.example.id

  topic {
    topic_arn     = aws_sns_topic.example.arn
    events        = ["s3:ObjectCreated:*"]
    filter_suffix = ".log"
  }
}