provider "aws" {
  region = "us-east-1"
}

resource "aws_lightsail_instance" "wordpress" {
  name              = "wordpress-instance"
  availability_zone = "us-east-1a"
  blueprint_id     = "wordpress"
  bundle_id        = "micro_2_0"  # You can change this to any available bundle 
  key_pair_name    = aws_lightsail_key_pair.default.name

  tags = {
    Name = "WordPress Instance"
  }
}

resource "aws_lightsail_key_pair" "default" {
  name       = "default-keypair"
  public_key = file("~/.ssh/id_rsa.pub") # Ensure you have your public key at this location
}

output "instance_ip" {
  value = aws_lightsail_instance.wordpress.public_ip_address
}