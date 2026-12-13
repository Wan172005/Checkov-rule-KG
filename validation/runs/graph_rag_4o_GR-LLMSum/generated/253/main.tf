provider "aws" {
  region = "us-east-1"
}

# Create an AWS Chime Voice Connector
resource "aws_chime_voice_connector" "voice_connector" {
  name               = "encrypted-voice-connector"
  require_encryption = true
  aws_region         = "us-east-1"
}

# Create an SNS Topic for streaming notifications
resource "aws_sns_topic" "streaming_notifications" {
  name = "voice-connector-streaming-notifications"
}

# Configure streaming for the voice connector
resource "aws_chime_voice_connector_streaming" "streaming_config" {
  voice_connector_id             = aws_chime_voice_connector.voice_connector.id
  data_retention                 = 5
  disabled                       = true
  streaming_notification_targets = [aws_sns_topic.streaming_notifications.arn]
}