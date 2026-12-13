provider "aws" {
  region = "us-east-1"
}

# IAM Policy Document for SNS Topic
data "aws_iam_policy_document" "sns_publish_policy" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["s3.amazonaws.com"]
    }

    actions   = ["SNS:Publish"]
    resources = ["arn:aws:sns:us-east-1:123456789012:s3-event-notification-topic"]

    condition {
      test     = "ArnLike"
      variable = "aws:SourceArn"
      values   = [aws_s3_bucket.bucket.arn]
    }
  }
}

# SNS Topic
resource "aws_sns_topic" "s3_event_notification_topic" {
  name   = "s3-event-notification-topic"
  policy = data.aws_iam_policy_document.sns_publish_policy.json
}

# S3 Bucket
resource "aws_s3_bucket" "bucket" {
  bucket = "your-bucket-name"
}

# S3 Bucket Notification Configuration
resource "aws_s3_bucket_notification" "bucket_notification" {
  bucket = aws_s3_bucket.bucket.id

  topic {
    topic_arn     = aws_sns_topic.s3_event_notification_topic.arn
    events        = ["s3:ObjectCreated:*"]
    filter_suffix = ".log"
  }
}