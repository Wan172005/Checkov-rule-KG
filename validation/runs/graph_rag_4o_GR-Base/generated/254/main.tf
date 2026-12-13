provider "aws" {
  region = "us-east-1"
}

# Create an IAM Role for Media Insights Pipeline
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

resource "aws_iam_role" "media_insights_role" {
  name               = "MediaInsightsResourceAccessRole"
  assume_role_policy = data.aws_iam_policy_document.assume_role.json
}

# Create a Kinesis Stream for Media Insights
resource "aws_kinesis_stream" "media_stream" {
  name        = "MediaStream"
  shard_count = 2
}

# Create an AWS Chime Voice Connector
resource "aws_chime_voice_connector" "voice_connector" {
  name               = "VoiceConnectorTest"
  require_encryption = true
}

# Create a Media Insights Pipeline Configuration
resource "aws_chimesdkmediapipelines_media_insights_pipeline_configuration" "media_insights_config" {
  name                     = "MediaInsightsConfig"
  resource_access_role_arn = aws_iam_role.media_insights_role.arn

  elements {
    type = "AmazonTranscribeCallAnalyticsProcessor"
    amazon_transcribe_call_analytics_processor_configuration {
      language_code = "en-US"
    }
  }

  elements {
    type = "KinesisDataStreamSink"
    kinesis_data_stream_sink_configuration {
      insights_target = aws_kinesis_stream.media_stream.arn
    }
  }
}

# Configure Streaming for the Chime Voice Connector
resource "aws_chime_voice_connector_streaming" "streaming_config" {
  disabled                       = false
  voice_connector_id             = aws_chime_voice_connector.voice_connector.id
  data_retention                 = 7
  streaming_notification_targets = ["SQS"]

  media_insights_configuration {
    disabled          = false
    configuration_arn = aws_chimesdkmediapipelines_media_insights_pipeline_configuration.media_insights_config.arn
  }
}