provider "aws" {
  region = "us-east-1"  # Change to your preferred region
}

resource "aws_lightsail_key_pair" "this" {
  name   = "my-key-pair"
  public_key = file("~/.ssh/my-key.pub")  # Update with your public key path
}

resource "aws_lightsail_instance" "this" {
  name              = "my-lightsail-instance"
  availability_zone = "us-east-1a"  # Update if necessary
  instance_bundle   = "nano_2_x.large"  # Change to your preferred bundle
  blueprint_id      = "ubuntu_20_04"  # Change to your preferred blueprint
  key_pair_name      = aws_lightsail_key_pair.this.name

  tags = {
    Name = "MyLightsailInstance"
  }
}