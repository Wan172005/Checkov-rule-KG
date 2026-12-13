provider "aws" {
  region = "us-east-1"
}

resource "aws_chime_voice_connector" "example" {
  name = "example-voice-connector"
  aws_region = "us-east-1"
  require_encryption = false
}

resource "aws_chime_voice_connector_logging" "example" {
  voice_connector_id = aws_chime_voice_connector.example.id
  enable_media_metrics = true
  enable_error_metrics = false
  enable_call_records = false
}