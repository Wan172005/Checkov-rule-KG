# Provider Configuration
provider "aws" {
  region = "us-east-1"
}

# Lightsail Instance
resource "aws_lightsail_instance" "example" {
  name              = "example-instance"
  availability_zone = "us-east-1a"
  blueprint_id      = "amazon_linux_2" # Replace with desired blueprint ID
  bundle_id         = "nano_2_0"       # Replace with desired bundle ID
  key_pair_name     = "example-key"    # Replace with your Lightsail key pair name

  tags = {
    Environment = "Production"
    Project     = "LightsailDemo"
  }
}

# Lightsail Static IP
resource "aws_lightsail_static_ip" "example" {
  name = "example-static-ip"
}

# Attach Static IP to Lightsail Instance
resource "aws_lightsail_static_ip_attachment" "example" {
  static_ip_name = aws_lightsail_static_ip.example.name
  instance_name  = aws_lightsail_instance.example.name
}