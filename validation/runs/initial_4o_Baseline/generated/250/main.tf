provider "aws" {
  region = "us-east-1"
}

resource "aws_chime_voice_connector" "example" {
  name                    = "example-voice-connector"
  require_encryption     = false
  region                 = "us-east-1"
  outside_calling        = true
}

resource "aws_chime_voice_connector_logging" "example" {
  voice_connector_id         = aws_chime_voice_connector.example.id
  enable_sip_logs           = false
  enable_media_metric_logs   = true
}