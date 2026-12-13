provider "aws" {
  region = "us-east-1"
}

# Create an AWS Chime Voice Connector
resource "aws_chime_voice_connector" "default" {
  name               = "voice-connector-example"
  require_encryption = true
}

# Create an Amazon Kinesis Stream
resource "aws_kinesis_stream" "example" {
  name        = "media-stream-example"
  shard_count = 2
}

# IAM Role for Media Insights Configuration
data "aws_iam_policy_document" "assume_role" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["mediapipelines.chime.amazonaws.com"]
    }

    actions = ["sts:AssumeRole"]
  }
}

resource "aws_iam_role" "example" {
  name               = "MediaInsightsResourceAccessRole"
  assume_role_policy = data.aws_iam_policy_document.assume_role.json
}

# Media Insights Pipeline Configuration
resource "aws_chimesdkmediapipelines_media_insights_pipeline_configuration" "example" {
  name                     = "MediaInsightsConfig"
  resource_access_role_arn = aws_iam_role.example.arn

  elements {
    type = "AmazonTranscribeCallAnalyticsProcessor"
    amazon_transcribe_call_analytics_processor_configuration {
      language_code = "en-US"
    }
  }

  elements {
    type = "KinesisDataStreamSink"
    kinesis_data_stream_sink_configuration {
      insights_target = aws_kinesis_stream.example.arn
    }
  }
}

# Configure Streaming for the Voice Connector
resource "aws_chime_voice_connector_streaming" "default" {
  disabled                       = false
  voice_connector_id             = aws_chime_voice_connector.default.id
  data_retention                 = 7
  streaming_notification_targets = ["SQS"]

  media_insights_configuration {
    disabled          = false
    configuration_arn = aws_chimesdkmediapipelines_media_insights_pipeline_configuration.example.arn
  }
}