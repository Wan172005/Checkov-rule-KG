provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

# Create the IAM policy document for the SNS topic
data "aws_iam_policy_document" "sns_publish_policy" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["s3.amazonaws.com"]
    }

    actions   = ["SNS:Publish"]
    resources = [aws_sns_topic.s3_event_notification_topic.arn]

    condition {
      test     = "ArnLike"
      variable = "aws:SourceArn"
      values   = [aws_s3_bucket.your_bucket.arn]
    }
  }
}

# Create the SNS topic
resource "aws_sns_topic" "s3_event_notification_topic" {
  name   = "s3-event-notification-topic"
  policy = data.aws_iam_policy_document.sns_publish_policy.json
}

# Create the S3 bucket
resource "aws_s3_bucket" "your_bucket" {
  bucket = "your-bucket-name"

  tags = {
    Name        = "Your Bucket"
    Environment = "Production"
  }
}

# Configure S3 bucket notifications to send events to the SNS topic
resource "aws_s3_bucket_notification" "bucket_notification" {
  bucket = aws_s3_bucket.your_bucket.id

  topic {
    topic_arn     = aws_sns_topic.s3_event_notification_topic.arn
    events        = ["s3:ObjectCreated:*"]
    filter_suffix = ".log"
  }
}