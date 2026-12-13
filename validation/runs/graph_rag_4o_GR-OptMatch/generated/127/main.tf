provider "aws" {
  region = "us-east-1"
}

# Create the VPC
resource "aws_vpc" "custom_vpc" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "CustomVPC"
  }
}

# Create Subnet in us-east-1a
resource "aws_subnet" "subnet_a" {
  vpc_id                  = aws_vpc.custom_vpc.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "us-east-1a"
  map_public_ip_on_launch = true

  tags = {
    Name = "SubnetA"
  }
}

# Create Subnet in us-east-1b
resource "aws_subnet" "subnet_b" {
  vpc_id                  = aws_vpc.custom_vpc.id
  cidr_block              = "10.0.2.0/24"
  availability_zone       = "us-east-1b"
  map_public_ip_on_launch = true

  tags = {
    Name = "SubnetB"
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

# Create EC2 instance in Subnet A
resource "aws_instance" "instance_a" {
  ami           = data.aws_ami.amazon_linux_2.id
  instance_type = "t2.micro"
  subnet_id     = aws_subnet.subnet_a.id

  tags = {
    Name = "InstanceA"
  }
}

# Create EC2 instance in Subnet B
resource "aws_instance" "instance_b" {
  ami           = data.aws_ami.amazon_linux_2.id
  instance_type = "t2.micro"
  subnet_id     = aws_subnet.subnet_b.id

  tags = {
    Name = "InstanceB"
  }
}

# Create EBS volume for Instance A
resource "aws_ebs_volume" "volume_a" {
  availability_zone = aws_subnet.subnet_a.availability_zone
  size              = 50
  type              = "gp2"

  tags = {
    Name = "VolumeA"
  }
}

# Attach EBS volume to Instance A
resource "aws_volume_attachment" "attach_volume_a" {
  device_name = "/dev/xvdf"
  instance_id = aws_instance.instance_a.id
  volume_id   = aws_ebs_volume.volume_a.id
}

# Create EBS volume for Instance B
resource "aws_ebs_volume" "volume_b" {
  availability_zone = aws_subnet.subnet_b.availability_zone
  size              = 50
  type              = "gp2"

  tags = {
    Name = "VolumeB"
  }
}

# Attach EBS volume to Instance B
resource "aws_volume_attachment" "attach_volume_b" {
  device_name = "/dev/xvdf"
  instance_id = aws_instance.instance_b.id
  volume_id   = aws_ebs_volume.volume_b.id
}