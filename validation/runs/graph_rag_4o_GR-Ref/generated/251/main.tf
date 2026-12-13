# Provider Configuration
provider "aws" {
  region = "us-east-1"
}

# AWS Chime Voice Connector
resource "aws_chime_voice_connector" "example" {
  name               = "example-voice-connector"
  require_encryption = true
  aws_region         = "us-east-1" # Optional, defaults to us-east-1
}

# AWS Chime Voice Connector Logging
resource "aws_chime_voice_connector_logging" "example" {
  voice_connector_id       = aws_chime_voice_connector.example.id
  enable_media_metric_logs = true
  enable_sip_logs          = false # Explicitly disabling SIP logs
}