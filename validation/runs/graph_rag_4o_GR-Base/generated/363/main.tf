provider "aws" {
  region = "us-east-1" # Ensure this region supports Lightsail
}

# Create a Lightsail instance
resource "aws_lightsail_instance" "example" {
  name              = "example-instance"
  availability_zone = "us-east-1a" # Specify the availability zone
  blueprint_id      = "amazon_linux_2" # Example blueprint ID
  bundle_id         = "nano_2_0" # Example bundle ID
  key_pair_name     = "example-key-pair" # Replace with your key pair name

  tags = {
    Environment = "Production"
    Project     = "LightsailDemo"
  }
}

# Allocate a static IP
resource "aws_lightsail_static_ip" "example" {
  name = "example-static-ip"
}

# Attach the static IP to the Lightsail instance
resource "aws_lightsail_static_ip_attachment" "example" {
  static_ip_name = aws_lightsail_static_ip.example.name
  instance_name  = aws_lightsail_instance.example.name
}