provider "aws" {
  region = "us-east-1"
}

# Create an Amazon Chime Voice Connector
resource "aws_chime_voice_connector" "voice_connector" {
  name               = "example-voice-connector"
  require_encryption = true
}

# Create a Kinesis Stream for media streaming
resource "aws_kinesis_stream" "media_stream" {
  name        = "media-stream-example"
  shard_count = 1
}

# IAM Role for Media Insights Configuration (if needed)
data "aws_iam_policy_document" "assume_role_policy" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["mediapipelines.chime.amazonaws.com"]
    }

    actions = ["sts:AssumeRole"]
  }
}

resource "aws_iam_role" "media_insights_role" {
  name               = "media-insights-role"
  assume_role_policy = data.aws_iam_policy_document.assume_role_policy.json
}

# Configure media streaming for the Voice Connector
resource "aws_chime_voice_connector_streaming" "voice_connector_streaming" {
  voice_connector_id             = aws_chime_voice_connector.voice_connector.id
  data_retention                 = 7
  disabled                       = false
  streaming_notification_targets = ["SQS"]

  media_insights_configuration {
    disabled          = false
    configuration_arn = aws_kinesis_stream.media_stream.arn
  }
}