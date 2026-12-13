provider "aws" {
  region = "us-east-1"
}

# Create the first Chime Voice Connector
resource "aws_chime_voice_connector" "vc1" {
  name               = "connector-test-1"
  require_encryption = true
  aws_region         = "us-east-1"
}

# Create the second Chime Voice Connector
resource "aws_chime_voice_connector" "vc2" {
  name               = "connector-test-2"
  require_encryption = true
  aws_region         = "us-west-2"
}

# Create the Chime Voice Connector Group
resource "aws_chime_voice_connector_group" "group" {
  name = "test-group"

  # Add the first connector with priority 1
  connector {
    voice_connector_id = aws_chime_voice_connector.vc1.id
    priority           = 1
  }

  # Add the second connector with priority 3
  connector {
    voice_connector_id = aws_chime_voice_connector.vc2.id
    priority           = 3
  }
}