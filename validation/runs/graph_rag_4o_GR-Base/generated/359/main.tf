provider "aws" {
  region = "us-east-1"
}

resource "aws_lightsail_instance" "basic_instance" {
  name              = "basic-lightsail-instance"
  availability_zone = "us-east-1a"
  blueprint_id      = "amazon_linux_2"
  bundle_id         = "nano_2_0"
  key_pair_name     = "default-key-pair"

  user_data = <<EOF
#!/bin/bash
echo "Hello, Lightsail!" > /home/ec2-user/hello.txt
EOF

  tags = {
    Environment = "Development"
    Project     = "LightsailDemo"
  }
}