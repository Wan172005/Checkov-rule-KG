provider "aws" {
  region = "us-east-1"
}

data "aws_ami" "latest_amazon_linux" {
  most_recent = true

  owners = ["137112412989"] # Amazon's official AMI owner ID
  filters {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }
}

resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"
}

resource "aws_subnet" "subnet_a" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.1.0/24"
  availability_zone = "us-east-1a"
}

resource "aws_subnet" "subnet_b" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.2.0/24"
  availability_zone = "us-east-1b"
}

resource "aws_ebs_volume" "ebs_volume_a" {
  availability_zone = "us-east-1a"
  size             = 50
}

resource "aws_ebs_volume" "ebs_volume_b" {
  availability_zone = "us-east-1b"
  size             = 50
}

resource "aws_instance" "instance_a" {
  ami           = data.aws_ami.latest_amazon_linux.id
  instance_type = "t2.micro"
  subnet_id     = aws_subnet.subnet_a.id

  ebs_block_device {
    volume_id = aws_ebs_volume.ebs_volume_a.id
  }
}

resource "aws_instance" "instance_b" {
  ami           = data.aws_ami.latest_amazon_linux.id
  instance_type = "t2.micro"
  subnet_id     = aws_subnet.subnet_b.id

  ebs_block_device {
    volume_id = aws_ebs_volume.ebs_volume_b.id
  }
}