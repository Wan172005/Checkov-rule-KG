provider "aws" {
  region = "us-east-1"
}

resource "aws_lightsail_instance" "example" {
  name              = "example-instance"
  availability_zone = "us-east-1b"
  blueprint_id      = "amazon_linux_2" # Replace with the desired blueprint ID
  bundle_id         = "nano_2_0"       # Replace with the desired bundle ID
  ip_address_type   = "dualstack"      # Enables dualstack IP (IPv4 and IPv6)
  key_pair_name     = "example-key"    # Replace with your Lightsail key pair name

  tags = {
    Environment = "Production"
  }
}

resource "aws_lightsail_static_ip" "example" {
  name = "example-static-ip"
}

resource "aws_lightsail_static_ip_attachment" "example" {
  static_ip_name = aws_lightsail_static_ip.example.name
  instance_name  = aws_lightsail_instance.example.name
}