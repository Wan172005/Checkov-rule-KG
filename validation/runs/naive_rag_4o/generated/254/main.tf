provider "aws" {
  region = "us-east-1"
}

resource "aws_kinesis_stream" "media_stream" {
  name        = "MediaStream"
  shard_count = 2
}

resource "aws_chime_voice_connector" "voice_connector" {
  name               = "MediaVoiceConnector"
  require_encryption = true
}

resource "aws_chime_voice_connector_streaming" "streaming_config" {
  voice_connector_id             = aws_chime_voice_connector.voice_connector.id
  data_retention                 = 24  # Retention period in hours
  disabled                       = false
  streaming_notification_targets = ["SQS"]  # Example notification target
}