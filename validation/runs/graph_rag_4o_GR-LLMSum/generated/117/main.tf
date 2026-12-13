provider "aws" {
  region = "us-east-1"
}

# Create an IAM policy document for SNS topic permissions
data "aws_iam_policy_document" "sns_publish_policy" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["s3.amazonaws.com"]
    }

    actions   = ["SNS:Publish"]
    resources = ["arn:aws:sns:us-east-1:123456789012:s3-event-notification-topic"] # Replace with your AWS Account ID

    condition {
      test     = "ArnLike"
      variable = "aws:SourceArn"
      values   = [aws_s3_bucket.bucket.arn]
    }
  }
}

# Create an SNS topic
resource "aws_sns_topic" "topic" {
  name   = "s3-event-notification-topic"
  policy = data.aws_iam_policy_document.sns_publish_policy.json
}

# Create an S3 bucket
resource "aws_s3_bucket" "bucket" {
  bucket = "your-bucket-name"
}

# Configure S3 bucket notifications to send events to the SNS topic
resource "aws_s3_bucket_notification" "bucket_notification" {
  bucket = aws_s3_bucket.bucket.id

  topic {
    topic_arn     = aws_sns_topic.topic.arn
    events        = ["s3:ObjectCreated:*"]
    filter_suffix = ".log"
  }
}