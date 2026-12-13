# Provider Configuration
provider "aws" {
  region = "us-east-1"
}

# Create the Chime Voice Connector
resource "aws_chime_voice_connector" "example" {
  name               = "example-voice-connector"
  require_encryption = true
  aws_region         = "us-east-1"
}

# Enable logging for the Chime Voice Connector
resource "aws_chime_voice_connector_logging" "example" {
  voice_connector_id       = aws_chime_voice_connector.example.id
  enable_media_metric_logs = true
  enable_sip_logs          = false
}