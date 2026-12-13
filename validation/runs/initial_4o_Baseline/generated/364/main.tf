provider "aws" {
  region = "us-east-1"
}

resource "aws_lightsail_instance" "example" {
  name              = "example-lightsail-instance"
  availability_zone = "us-east-1a"
  blueprint_id     = "linux_ubuntu_20_04"
  bundle_id        = "nano_2_0"
  
  tags = {
    Name = "My Lightsail Instance"
  }
}

resource "aws_lightsail_instance_public_ip" "dualstack_ip" {
  instance_name = aws_lightsail_instance.example.name
  ip_address    = aws_lightsail_instance.example.public_ip_address
}

output "instance_ip" {
  value = aws_lightsail_instance.example.public_ip_address
}