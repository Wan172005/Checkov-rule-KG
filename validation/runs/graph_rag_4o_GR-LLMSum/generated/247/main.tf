# Provider Configuration
provider "aws" {
  region = "us-east-1"
}

# First Chime Voice Connector
resource "aws_chime_voice_connector" "vc1" {
  name               = "voice-connector-1"
  require_encryption = true
  aws_region         = "us-east-1"
}

# Second Chime Voice Connector
resource "aws_chime_voice_connector" "vc2" {
  name               = "voice-connector-2"
  require_encryption = true
  aws_region         = "us-west-2"
}

# Chime Voice Connector Group
resource "aws_chime_voice_connector_group" "group" {
  name = "voice-connector-group"

  # Add the first connector with priority 1
  connector {
    voice_connector_id = aws_chime_voice_connector.vc1.id
    priority           = 1
  }

  # Add the second connector with priority 2
  connector {
    voice_connector_id = aws_chime_voice_connector.vc2.id
    priority           = 2
  }
}