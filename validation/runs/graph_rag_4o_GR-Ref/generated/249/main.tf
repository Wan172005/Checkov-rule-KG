provider "aws" {
  region = "us-east-1"
}

# First AWS Chime Voice Connector
resource "aws_chime_voice_connector" "vc1" {
  name               = "voice-connector-1"
  require_encryption = true
  aws_region         = "us-east-1"
}

# Second AWS Chime Voice Connector
resource "aws_chime_voice_connector" "vc2" {
  name               = "voice-connector-2"
  require_encryption = true
  aws_region         = "us-west-2"
}

# AWS Chime Voice Connector Group
resource "aws_chime_voice_connector_group" "group" {
  name = "voice-connector-group"

  # Connector 1 with higher priority
  connector {
    voice_connector_id = aws_chime_voice_connector.vc1.id
    priority           = 1
  }

  # Connector 2 with lower priority
  connector {
    voice_connector_id = aws_chime_voice_connector.vc2.id
    priority           = 2
  }
}