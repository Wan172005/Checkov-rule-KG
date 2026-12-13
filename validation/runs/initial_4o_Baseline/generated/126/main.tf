provider "aws" {
  region = "us-east-1"
}

resource "aws_ami_from_instance" "latest_amazon_linux_2" {
  count           = 1
  source_instance_id = aws_instance.amazon_linux_instance.id
  name            = "latest-amazon-linux-2-ami"
  snapshot_without_reboot = true

  depends_on = [aws_instance.amazon_linux_instance]
}

resource "aws_instance" "amazon_linux_instance" {
  ami           = "ami-0c55b159cbfafe1f0" # Latest Amazon Linux 2 AMI as of October 2023
  instance_type = "t3a.medium" # This type provides 2 vCPUs and follows the core/threading requirements
  key_name      = "your-key-name" # Replace with your key name
  tags = {
    Name = "AmazonLinux2Instance"
  }
}

resource "aws_ami" "latest_amazon_linux_2_ami" {
  name             = "latest-amazon-linux-2"
  virtualization_type = "hvm"

  lifecycle {
    create_before_destroy = true
  }

  resource "aws_network_interface" "example" {
    count = 1

    subnet_id       = data.aws_subnet.example.id
    security_groups = [aws_security_group.example.id]
    tags = {
      Name = "example_eni"
    }
  }
}