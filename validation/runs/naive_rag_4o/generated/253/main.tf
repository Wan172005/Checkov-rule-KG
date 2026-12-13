provider "aws" {
  region = "us-east-1"
}

# Create an SNS topic for streaming notifications
resource "aws_sns_topic" "streaming_notifications" {
  name = "chime-streaming-notifications"
}

# Create an AWS Chime Voice Connector with encryption enabled
resource "aws_chime_voice_connector" "voice_connector" {
  name               = "encrypted-voice-connector"
  require_encryption = true
}

# Configure streaming for the Chime Voice Connector
resource "aws_chime_voice_connector_streaming" "voice_connector_streaming" {
  voice_connector_id             = aws_chime_voice_connector.voice_connector.id
  data_retention                 = 5
  disabled                       = true
  streaming_notification_targets = [aws_sns_topic.streaming_notifications.arn]
}