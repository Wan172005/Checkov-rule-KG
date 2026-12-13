provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_role" "chime_voice_connector_role" {
  name = "chime_voice_connector_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Principal = {
          Service = "chime.amazonaws.com"
        }
        Effect = "Allow"
        Sid    = "
      },
    ]
  })
}

resource "aws_chime_voice_connector" "example" {
  name       = "example-voice-connector"
  aws_region = "us-east-1"
  encryption = true

  // Use the IAM role for this resource
  require_encryption = true
  outbound_host_key  = "example-key"
}

resource "aws_chime_voice_connector_streaming_configuration" "example" {
  voice_connector_id = aws_chime_voice_connector.example.id
  data_retention_in_hours = 5

  // Notification configurations
  streaming_notification_target = {
    sns_sn = aws_sns_topic.example.arn
  }

  // Disable streaming to Amazon Kinesis
  enable_kinesis_streaming = false
}

resource "aws_sns_topic" "example" {
  name = "example-sns-topic"
}