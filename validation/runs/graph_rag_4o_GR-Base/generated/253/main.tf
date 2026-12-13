provider "aws" {
  region = "us-east-1"
}

# Create the AWS Chime Voice Connector
resource "aws_chime_voice_connector" "voice_connector" {
  name               = "encrypted-voice-connector"
  require_encryption = true
}

# Create an IAM policy for SNS access
data "aws_iam_policy_document" "sns_access_policy" {
  statement {
    effect = "Allow"
    actions = [
      "sns:Publish"
    ]
    resources = [
      "arn:aws:sns:us-east-1:*:*"
    ]
  }
}

# Create an IAM role for SNS access
resource "aws_iam_role" "sns_access_role" {
  name               = "SNSAccessRole"
  assume_role_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Service": "chime.amazonaws.com"
      },
      "Action": "sts:AssumeRole"
    }
  ]
}
EOF
}

# Attach the SNS access policy to the IAM role
resource "aws_iam_policy" "sns_access_policy" {
  name   = "SNSAccessPolicy"
  policy = data.aws_iam_policy_document.sns_access_policy.json
}

resource "aws_iam_role_policy_attachment" "sns_access_policy_attachment" {
  role       = aws_iam_role.sns_access_role.name
  policy_arn = aws_iam_policy.sns_access_policy.arn
}

# Configure streaming for the AWS Chime Voice Connector
resource "aws_chime_voice_connector_streaming" "voice_connector_streaming" {
  voice_connector_id             = aws_chime_voice_connector.voice_connector.id
  data_retention                 = 5
  disabled                       = true
  streaming_notification_targets = ["SNS"]
}