provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_role" "chime_voice_connector_role" {
  name = "chime_voice_connector_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Principal = {
        Service = "chime.amazonaws.com"
      }
      Effect    = "Allow"
      Sid       = "
    }]
  })
}

resource "aws_kinesis_stream" "media_stream" {
  name        = "MediaStream"
  shard_count = 1
}

resource "aws_chime_voice_connector" "example" {
  name = "ExampleVoiceConnector"
  region = "us-east-1"
  require_encryption = true

  # Streaming configuration
  streaming_media = {
    media_stream_arn = aws_kinesis_stream.media_stream.arn
  }

  # Assign the IAM role to the voice connector
  aws_iam_role_arn = aws_iam_role.chime_voice_connector_role.arn
}

output "kinesis_stream_arn" {
  value = aws_kinesis_stream.media_stream.arn
}

output "voice_connector_id" {
  value = aws_chime_voice_connector.example.id
}