provider "aws" {
  region = "us-east-1"
}

resource "aws_lightsail_instance" "default" {
  name              = "my-default-instance"
  availability_zone = "us-east-1a"
  blueprint_id     = "ubuntu_20_04" # This is a default blueprint
  bundle_id        = "micro_2_0"     # This is a small instance bundle

  key_pair_name = aws_lightsail_key_pair.default.key_pair_name
}

resource "aws_lightsail_key_pair" "default" {
  key_pair_name = "my-default-key"
  public_key    = file("~/.ssh/id_rsa.pub") # Replace with the path to your public key
}

output "instance_ip" {
  value = aws_lightsail_instance.default.private_ip_address
}