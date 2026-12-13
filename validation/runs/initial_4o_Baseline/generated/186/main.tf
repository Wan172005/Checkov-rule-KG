provider "aws" {
  region = "us-east-1"
}

resource "aws_instance" "my_amazon_linux" {
  ami           = data.aws_ami.amazon_linux.id
  instance_type = "t3.2xlarge"  # 2 vCPUs with 2 threads per core

  tags = {
    Name = "AmazonLinux2"
  }
}

data "aws_ami" "amazon_linux" {
  most_recent = true

  owners = ["137112412989"]  # Amazon's owner ID for Amazon Linux 2

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }
}