provider "aws" {
  region = "us-east-1"
}

# Create a custom VPC
resource "aws_vpc" "custom_vpc" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "CustomVPC"
  }
}

# Create Subnet 1 in us-east-1a
resource "aws_subnet" "subnet_1" {
  vpc_id            = aws_vpc.custom_vpc.id
  cidr_block        = "10.0.1.0/24"
  availability_zone = "us-east-1a"

  tags = {
    Name = "Subnet1"
  }
}

# Create Subnet 2 in us-east-1b
resource "aws_subnet" "subnet_2" {
  vpc_id            = aws_vpc.custom_vpc.id
  cidr_block        = "10.0.2.0/24"
  availability_zone = "us-east-1b"

  tags = {
    Name = "Subnet2"
  }
}

# Fetch the latest Amazon Linux 2 AMI
data "aws_ami" "amazon_linux_2" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }
}

# Create EC2 Instance 1 in Subnet 1
resource "aws_instance" "instance_1" {
  ami           = data.aws_ami.amazon_linux_2.id
  instance_type = "t2.micro"
  subnet_id     = aws_subnet.subnet_1.id

  tags = {
    Name = "Instance1"
  }
}

# Create EC2 Instance 2 in Subnet 2
resource "aws_instance" "instance_2" {
  ami           = data.aws_ami.amazon_linux_2.id
  instance_type = "t2.micro"
  subnet_id     = aws_subnet.subnet_2.id

  tags = {
    Name = "Instance2"
  }
}

# Create a 50 GB EBS Volume for Instance 1
resource "aws_ebs_volume" "volume_1" {
  availability_zone = "us-east-1a"
  size              = 50

  tags = {
    Name = "Volume1"
  }
}

# Attach the EBS Volume to Instance 1
resource "aws_volume_attachment" "attach_volume_1" {
  device_name = "/dev/xvdf"
  volume_id   = aws_ebs_volume.volume_1.id
  instance_id = aws_instance.instance_1.id
}

# Create a 50 GB EBS Volume for Instance 2
resource "aws_ebs_volume" "volume_2" {
  availability_zone = "us-east-1b"
  size              = 50

  tags = {
    Name = "Volume2"
  }
}

# Attach the EBS Volume to Instance 2
resource "aws_volume_attachment" "attach_volume_2" {
  device_name = "/dev/xvdf"
  volume_id   = aws_ebs_volume.volume_2.id
  instance_id = aws_instance.instance_2.id
}