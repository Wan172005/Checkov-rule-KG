terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

# Create the first Chime Voice Connector
resource "aws_chime_voice_connector" "vc1" {
  name               = "voice-connector-1"
  require_encryption = true
  aws_region         = "us-east-1"
}

# Create the second Chime Voice Connector
resource "aws_chime_voice_connector" "vc2" {
  name               = "voice-connector-2"
  require_encryption = true
  aws_region         = "us-west-2"
}

# Group the two Voice Connectors together
resource "aws_chime_voice_connector_group" "group" {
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