provider "aws" {
  region = "us-east-1"
}

# Create a Lightsail Instance
resource "aws_lightsail_instance" "example" {
  name              = "example-instance"
  availability_zone = "us-east-1a"
  blueprint_id      = "amazon_linux_2" # Replace with a valid blueprint ID
  bundle_id         = "nano_2_0"       # Replace with a valid bundle ID
  ip_address_type   = "dualstack"      # Enable dualstack IP (IPv4 and IPv6)

  tags = {
    Environment = "Test"
  }
}

# Allocate a Static IP
resource "aws_lightsail_static_ip" "example" {
  name = "example-static-ip"
}

# Attach the Static IP to the Lightsail Instance
resource "aws_lightsail_static_ip_attachment" "example" {
  static_ip_name = aws_lightsail_static_ip.example.name
  instance_name  = aws_lightsail_instance.example.name
}