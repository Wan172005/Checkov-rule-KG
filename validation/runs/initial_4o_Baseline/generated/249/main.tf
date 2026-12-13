provider "aws" {
  region = "us-west-2"
}

resource "aws_chime_voice_connector" "voice_connector_1" {
  name            = "Voice Connector 1"
  region          = "us-west-2"
  encryption      = true
  require_encryption = true
}

resource "aws_chime_voice_connector" "voice_connector_2" {
  name            = "Voice Connector 2"
  region          = "us-west-2"
  encryption      = true
  require_encryption = true
}

resource "aws_chime_voice_connector_group" "voice_connector_group" {
  name = "Voice Connector Group"

  voice_connector {
    voice_connector_id = aws_chime_voice_connector.voice_connector_1.id
    priority          = 1
  }

  voice_connector {
    voice_connector_id = aws_chime_voice_connector.voice_connector_2.id
    priority          = 2
  }
}