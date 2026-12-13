provider "aws" {
  region = "us-east-1"
}

# Create a Lightsail Key Pair
resource "aws_lightsail_key_pair" "ssh_key_pair" {
  name = "lightsail_ssh_key"
}

# Create a Lightsail Instance
resource "aws_lightsail_instance" "lightsail_instance" {
  name              = "my-lightsail-instance"
  availability_zone = "us-east-1a" # Specify the availability zone
  blueprint_id      = "amazon_linux_2" # Specify the blueprint ID
  bundle_id         = "nano_3_0" # Specify the bundle ID
  key_pair_name     = aws_lightsail_key_pair.ssh_key_pair.name

  tags = {
    Environment = "Production"
    Project     = "LightsailDemo"
  }
}