# Provider Configuration
provider "aws" {
  region = "us-east-1"
}

# First AWS Chime Voice Connector
resource "aws_chime_voice_connector" "vc1" {
  name               = "voice-connector-1"
  require_encryption = true
  aws_region         = "us-east-1" # Region for the first connector
}

# Second AWS Chime Voice Connector
resource "aws_chime_voice_connector" "vc2" {
  name               = "voice-connector-2"
  require_encryption = true
  aws_region         = "us-west-2" # Region for the second connector
}

# AWS Chime Voice Connector Group
resource "aws_chime_voice_connector_group" "group" {
  name = "voice-connector-group"

  # Connector with priority 1
  connector {
    voice_connector_id = aws_chime_voice_connector.vc1.id
    priority           = 1
  }

  # Connector with priority 3
  connector {
    voice_connector_id = aws_chime_voice_connector.vc2.id
    priority           = 3
  }
}