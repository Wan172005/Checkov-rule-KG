# Provider Configuration
provider "aws" {
  region = "us-east-1" # Lightsail is supported in limited regions; ensure this is valid.
}

# Lightsail Static IP
resource "aws_lightsail_static_ip" "static_ip" {
  name = "example-static-ip"
}

# Lightsail Instance
resource "aws_lightsail_instance" "instance" {
  name              = "example-instance"
  availability_zone = "us-east-1b" # Replace with a valid AZ for Lightsail
  blueprint_id      = "amazon_linux_2" # Replace with a valid blueprint ID
  bundle_id         = "nano_3_0"       # Replace with a valid bundle ID
  key_pair_name     = "example-key-pair" # Replace with your Lightsail key pair name
}

# Attach Static IP to Lightsail Instance
resource "aws_lightsail_static_ip_attachment" "static_ip_attachment" {
  static_ip_name = aws_lightsail_static_ip.static_ip.name
  instance_name  = aws_lightsail_instance.instance.name
}