provider "aws" {
  region = "us-west-2"
}

resource "aws_sns_topic" "s3_event_notification_topic" {
  name = "s3-event-notification-topic"
}

data "aws_iam_policy_document" "s3_to_sns_policy" {
  statement {
    actions = ["SNS:Publish"]
    resources = [aws_sns_topic.s3_event_notification_topic.arn]
    
    condition {
      test     = "ArnEquals"
      variable = "aws:SourceArn"
      values   = [aws_s3_bucket.your_bucket.arn]
    }
  }
}

resource "aws_iam_role" "s3_event_role" {
  name = "s3_event_role"

  assume_role_policy = data "aws_iam_policy_document" "assume_role_policy" {
    statement {
      actions = ["sts:AssumeRole"]
      principals {
        type        = "Service"
        identifiers = ["s3.amazonaws.com"]
      }
    }
  }.json
}

resource "aws_iam_policy" "s3_to_sns_policy" {
  name   = "s3_to_sns_policy"
  policy = data.aws_iam_policy_document.s3_to_sns_policy.json
}

resource "aws_iam_role_policy_attachment" "s3_event_attachment" {
  policy_arn = aws_iam_policy.s3_to_sns_policy.arn
  role       = aws_iam_role.s3_event_role.name
}

resource "aws_s3_bucket" "your_bucket" {
  bucket = "your-bucket-name"
}

resource "aws_s3_bucket_notification" "s3_notification" {
  bucket = aws_s3_bucket.your_bucket.id

  topic {
    topic_arn = aws_sns_topic.s3_event_notification_topic.arn
    events    = ["s3:ObjectCreated:*"]

    filter_prefix = "
    filter_suffix = ".log"
  }
}