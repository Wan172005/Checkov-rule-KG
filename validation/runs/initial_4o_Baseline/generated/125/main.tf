provider "aws" {
  region = "us-east-1"
}

data "aws_ec2_shared_ami" "amazon_linux_2" {
  most_recent = true

  owners = ["137112412989"]
}

resource "aws_ami" "latest_amazon_linux_2" {
  name                  = "latest-amazon-linux-2"
  description           = "Latest Amazon Linux 2 AMI"
  virtualization_type   = "hvm"
  ebs_block_device {
    device_name = "/dev/sda1"
    volume_size = 8
    volume_type = "gp2"
    delete_on_termination = true
  }

  source_ami = data.aws_ec2_shared_ami.amazon_linux_2.id
}