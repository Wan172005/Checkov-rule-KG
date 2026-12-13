provider "aws" {
  region = "us-east-1"
}

resource "aws_chime_voice_connector" "voice_connector_1" {
  name        = "VoiceConnector1"
  region      = "us-east-1"
  encryption  = true
  require_encryption = true

  logging_configuration {
    enable        = true
    log_sink_type = "AmazonS3"
  }
}

resource "aws_chime_voice_connector" "voice_connector_2" {
  name        = "VoiceConnector2"
  region      = "us-east-1"
  encryption  = true
  require_encryption = true

  logging_configuration {
    enable        = true
    log_sink_type = "AmazonS3"
  }
}

resource "aws_chime_voice_connector_group" "voice_connector_group" {
  name = "VoiceConnectorGroup"

  connector {
    voice_connector_id = aws_chime_voice_connector.voice_connector_1.id
  }

  connector {
    voice_connector_id = aws_chime_voice_connector.voice_connector_2.id
  }
}