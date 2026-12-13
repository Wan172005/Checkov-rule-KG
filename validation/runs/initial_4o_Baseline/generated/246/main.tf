provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_role" "chime_voice_connector_role" {
  name               = "chime_voice_connector_role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect    = "Allow"
        Principal = {
          Service = "chime.amazonaws.com"
        }
        Action    = "sts:AssumeRole"
      },
    ]
  })
}

resource "aws_chime_voice_connector" "connector1" {
  name              = "VoiceConnector1"
  region            = "us-east-1"
  require_encryption = true
  voice_connector_id = "vc-1"

  # IAM role for the voice connector
  require_encryption = true
  encryption = {
    encryption_status = "ENABLED"
  }
}

resource "aws_chime_voice_connector" "connector2" {
  name              = "VoiceConnector2"
  region            = "us-east-1"
  require_encryption = true
  voice_connector_id = "vc-2"

  # IAM role for the voice connector
  require_encryption = true
  encryption = {
    encryption_status = "ENABLED"
  }
}

resource "aws_chime_voice_connector_group" "group" {
  name = "VoiceConnectorGroup"

  voice_connector_ids = [
    aws_chime_voice_connector.connector1.id,
    aws_chime_voice_connector.connector2.id,
  ]
}