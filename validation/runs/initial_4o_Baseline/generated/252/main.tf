provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_role" "chime_voice_connector_role" {
  name = "chime_voice_connector_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{
      Action = "sts:AssumeRole",
      Effect = "Allow",
      Principal = {
        Service = "chime.amazonaws.com"
      }
    }]
  })
}

resource "aws_chime_voice_connector" "example" {
  name                  = "example-voice-connector"
  region                = "us-east-1"
  require_encryption    = true
  logging_configuration {
    enable_media_metric_logging = true
  }

  @depends_on = [aws_iam_role.chime_voice_connector_role]
}

resource "aws_chime_voice_connector_logging_configuration" "example_logging" {
  voice_connector_id             = aws_chime_voice_connector.example.id
  enable_media_metric_logging     = true
}