provider "aws" {
  region = "us-west-2"
}

# Create a VPC
resource "aws_vpc" "example_vpc" {
  cidr_block = "10.0.0.0/16"
  enable_dns_support = true
  enable_dns_hostnames = true

  tags = {
    Name = "example-vpc"
  }
}

# Create a subnet within the VPC
resource "aws_subnet" "example_subnet" {
  vpc_id            = aws_vpc.example_vpc.id
  availability_zone = "us-west-2a"
  cidr_block        = "10.0.1.0/24"

  tags = {
    Name = "example-subnet"
  }
}

# Create a security group for the EFS mount target
resource "aws_security_group" "efs_security_group" {
  name_prefix = "efs-sg-"
  vpc_id      = aws_vpc.example_vpc.id

  ingress {
    from_port   = 2049
    to_port     = 2049
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "efs-security-group"
  }
}

# Create an EFS file system
resource "aws_efs_file_system" "example_efs" {
  tags = {
    Name = "example-efs"
  }
}

# Create a mount target for the EFS
resource "aws_efs_mount_target" "example_mount_target" {
  file_system_id  = aws_efs_file_system.example_efs.id
  subnet_id       = aws_subnet.example_subnet.id
  security_groups = [aws_security_group.efs_security_group.id]
}