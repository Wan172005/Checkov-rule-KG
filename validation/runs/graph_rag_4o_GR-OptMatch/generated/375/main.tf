provider "aws" {
  region = "us-east-1"
}

resource "aws_lightsail_bucket" "example_bucket" {
  name      = "example-lightsail-bucket"
  bundle_id = "small_1_0"
  tags = {
    Environment = "Development"
    Purpose     = "Storage"
  }
}

resource "aws_lightsail_instance" "example_instance" {
  name              = "example-lightsail-instance"
  availability_zone = "us-east-1a"
  blueprint_id      = "amazon_linux_2"
  bundle_id         = "nano_3_0"
  key_pair_name     = "example-key-pair"
  tags = {
    Environment = "Development"
    Purpose     = "Compute"
  }

  # User data script to interact with the Lightsail bucket
  user_data = <<EOF
#!/bin/bash
yum install -y aws-cli
aws configure set region us-east-1
aws lightsail get-bucket --bucket-name ${aws_lightsail_bucket.example_bucket.name}
EOF
}