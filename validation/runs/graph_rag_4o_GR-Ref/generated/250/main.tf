provider "aws" {
  region = "us-east-1"
}

resource "aws_chime_voice_connector" "default" {
  name               = "voice-connector-example"
  require_encryption = true
}

resource "aws_chime_voice_connector_logging" "default" {
  voice_connector_id       = aws_chime_voice_connector.default.id
  enable_sip_logs          = false
  enable_media_metric_logs = true
}