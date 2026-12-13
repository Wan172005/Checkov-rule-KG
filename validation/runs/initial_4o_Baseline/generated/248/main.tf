provider "aws" {
  region = "us-west-2"
}

resource "aws_chime_voice_connector" "voice_connector_1" {
  name                      = "VoiceConnector1"
  require_encryption       = true
  region                   = "us-west-2"
  invoke_endpoint          = "https://example.com/invoke_endpoint"
}

resource "aws_chime_voice_connector" "voice_connector_2" {
  name                      = "VoiceConnector2"
  require_encryption       = true
  region                   = "us-west-2"
  invoke_endpoint          = "https://example.com/invoke_endpoint"
}

resource "aws_chime_voice_connector_group" "voice_connector_group" {
  name = "VoiceConnectorGroup"

  voice_connector {
    voice_connector_id = aws_chime_voice_connector.voice_connector_1.id
    priority          = 1
  }

  voice_connector {
    voice_connector_id = aws_chime_voice_connector.voice_connector_2.id
    priority          = 3
  }
}