provider "aws" {
  region = "us-west-2"
}

# Create a VPC
resource "aws_vpc" "example_vpc" {
  cidr_block = "10.0.0.0/16"
  tags = {
    Name = "example-vpc"
  }
}

# Create a Subnet within the VPC
resource "aws_subnet" "example_subnet" {
  vpc_id            = aws_vpc.example_vpc.id
  availability_zone = "us-west-2a"
  cidr_block        = "10.0.1.0/24"
  tags = {
    Name = "example-subnet"
  }
}

# Create a Security Group for the EFS Mount Target
resource "aws_security_group" "efs_security_group" {
  name        = "efs-security-group"
  description = "Allow NFS traffic for EFS"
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

# Create an EFS File System
resource "aws_efs_file_system" "example_efs" {
  creation_token = "example-efs"
  encrypted      = true

  tags = {
    Name = "example-efs"
  }
}

# Create an EFS Mount Target
resource "aws_efs_mount_target" "example_mount_target" {
  file_system_id = aws_efs_file_system.example_efs.id
  subnet_id      = aws_subnet.example_subnet.id
  security_groups = [aws_security_group.efs_security_group.id]
}