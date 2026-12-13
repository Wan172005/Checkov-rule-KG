provider "aws" {
  region = "us-east-1"
}

resource "aws_chime_voice_connector" "vc1" {
  name               = "voice-connector-east"
  require_encryption = true
  aws_region         = "us-east-1"
}

resource "aws_chime_voice_connector" "vc2" {
  name               = "voice-connector-west"
  require_encryption = true
  aws_region         = "us-west-2"
}

resource "aws_chime_voice_connector_group" "vc_group" {
  name = "voice-connector-group"

  connector {
    voice_connector_id = aws_chime_voice_connector.vc1.id
    priority           = 1
  }

  connector {
    voice_connector_id = aws_chime_voice_connector.vc2.id
    priority           = 2
  }
}