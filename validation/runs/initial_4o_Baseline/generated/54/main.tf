provider "aws" {
  region = "us-east-1"
}

resource "aws_connect_instance" "example" {
  identity_management_type = "SAML"
  inbound_calls_enabled   = true
  outbound_calls_enabled  = true
}

resource "aws_connect_bot_association" "kids_association" {
  instance_id = aws_connect_instance.example.id
  bot_id      = "arn:aws:connect:us-east-1:123456789012:bot/child-friendly-bot"

  tags = {
    Environment = "Development"
  }
}