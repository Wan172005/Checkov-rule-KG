provider "aws" {
  region = "us-east-1"
}

data "aws_ami" "amazon_linux_2" {
  most_recent = true

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  owners = ["amazon"] # Amazon-owned AMIs
}

resource "aws_instance" "amazon_linux_2_instance" {
  ami           = data.aws_ami.amazon_linux_2.id
  instance_type = "t3.micro"

  cpu_core_count       = 2
  cpu_threads_per_core = 2

  tags = {
    Name = "AmazonLinux2Instance"
  }
}