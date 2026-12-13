provider "aws" {
  region = "us-west-2"  # Change to your desired region
}

resource "aws_iam_role" "connect_bot_role" {
  name = "connect_bot_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Principal = {
          Service = "connect.amazonaws.com"
        }
        Effect    = "Allow"
        Sid       = "
      },
    ]
  })
}

resource "aws_connect_instance" "example" {
  identity_management_type = "SAML"
  instance_alias           = "example-connect-instance"
  inbound_calls_enabled     = true
  outbound_calls_enabled    = true
}

resource "aws_connect_bot_association" "example" {
  bot_identifier    = "my-bot-identifier"
  instance_id       = aws_connect_instance.example.id
  security_profile_id = aws_iam_role.connect_bot_role.arn
}