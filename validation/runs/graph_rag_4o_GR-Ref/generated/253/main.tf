provider "aws" {
  region = "us-east-1"
}

resource "aws_chime_voice_connector" "voice_connector" {
  name               = "encrypted-voice-connector"
  require_encryption = true
  aws_region         = "us-east-1"
}

resource "aws_chime_voice_connector_streaming" "voice_connector_streaming" {
  voice_connector_id             = aws_chime_voice_connector.voice_connector.id
  data_retention                 = 5
  disabled                       = true
  streaming_notification_targets = ["SNS"]
}