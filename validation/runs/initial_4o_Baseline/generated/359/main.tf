provider "aws" {
  region = "us-east-1"
}

resource "aws_lightsail_instance" "example" {
  name              = "example-instance"
  availability_zone = "us-east-1a"
  blueprint_id     = "ubuntu_20_04"
  bundle_id        = "micro_2_0"
  user_data        = <<-EOF
                    #!/bin/bash
                    echo "Hello, World!" > /home/ubuntu/hello.txt
                    EOF

  tags = {
    Name = "ExampleInstance"
  }
}

resource "aws_lightsail_key_pair" "example" {
  name       = "example-keypair"
  public_key = "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABAQCy..." # Replace with your own public key
}