provider "aws" {
  region = "us-west-2" # Specify your desired region
}

resource "aws_connect_instance" "example" {
  identity_management_type = "CONNECT_MANAGED"
  instance_alias          = "example-instance"
}

resource "aws_connect_bot_association" "example" {
  instance_id = aws_connect_instance.example.id
  bot_id      = "example-bot-id" # Replace with your actual bot ID
}