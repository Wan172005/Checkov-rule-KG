provider "aws" {
  region = "us-east-1"
}

resource "aws_chime_voice_connector" "voice_connector" {
  name               = "encrypted-voice-connector"
  require_encryption = true
}

resource "aws_chime_voice_connector_logging" "voice_connector_logging" {
  voice_connector_id       = aws_chime_voice_connector.voice_connector.id
  enable_sip_logs          = false
  enable_media_metric_logs = true
}