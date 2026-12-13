provider "aws" {
  region = "us-east-1"
}

# Create a new Lightsail Key Pair
resource "aws_lightsail_key_pair" "lightsail_key" {
  name = "lightsail_ssh_key"
}

# Create a Lightsail Instance
resource "aws_lightsail_instance" "lightsail_instance" {
  name              = "my_lightsail_instance"
  availability_zone = "us-east-1a"
  blueprint_id      = "amazon_linux_2" # Example blueprint ID
  bundle_id         = "nano_3_0"       # Example bundle ID
  key_pair_name     = aws_lightsail_key_pair.lightsail_key.name

  tags = {
    Environment = "Production"
  }
}