provider "aws" {
  region = "us-east-1" # Lightsail is supported in this region
}

resource "aws_lightsail_instance" "example" {
  name              = "example-instance"
  availability_zone = "us-east-1a" # Specify a valid availability zone
  blueprint_id      = "amazon_linux_2" # Replace with a valid blueprint ID
  bundle_id         = "nano_2_0" # Replace with a valid bundle ID
  key_pair_name     = "example-key-pair" # Replace with your Lightsail key pair name
  ip_address_type   = "dualstack" # Configures the instance to use dualstack IP
}

resource "aws_lightsail_static_ip" "example" {
  name = "example-static-ip"
}

resource "aws_lightsail_static_ip_attachment" "example" {
  static_ip_name = aws_lightsail_static_ip.example.name
  instance_name  = aws_lightsail_instance.example.name
}