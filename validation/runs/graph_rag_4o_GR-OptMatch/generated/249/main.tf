provider "aws" {
  region = "us-east-1"
}

# Create the first AWS Chime Voice Connector
resource "aws_chime_voice_connector" "vc1" {
  name               = "voice-connector-1"
  require_encryption = true
  aws_region         = "us-east-1"
}

# Create the second AWS Chime Voice Connector
resource "aws_chime_voice_connector" "vc2" {
  name               = "voice-connector-2"
  require_encryption = true
  aws_region         = "us-west-2"
}

# Create the AWS Chime Voice Connector Group
resource "aws_chime_voice_connector_group" "group" {
  name = "voice-connector-group"

  # Associate the first voice connector with the highest priority
  connector {
    voice_connector_id = aws_chime_voice_connector.vc1.id
    priority           = 1
  }

  # Associate the second voice connector with a lower priority
  connector {
    voice_connector_id = aws_chime_voice_connector.vc2.id
    priority           = 2
  }
}