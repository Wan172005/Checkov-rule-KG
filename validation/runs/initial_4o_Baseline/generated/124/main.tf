provider "aws" {
  region = "us-east-1"
}

data "aws_ami" "latest_amazon_linux_2" {
  most_recent = true

  owners = ["137112412989"] # Amazon's owner ID for Amazon Linux 2

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }
}

resource "aws_ami" "amazon_linux_2" {
  name                = "my-amazon-linux-2-ami"
  virtualization_type = "hvm"
  kernel_id          = data.aws_ami.latest_amazon_linux_2.kernel_id
  ramdisk_id         = data.aws_ami.latest_amazon_linux_2.ramdisk_id
  description         = "Latest Amazon Linux 2 AMI"
}