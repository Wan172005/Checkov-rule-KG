provider "aws" {
  region = "us-west-2"
}

# Create a VPC
resource "aws_vpc" "main" {
  cidr_block       = "10.0.0.0/16"
  enable_dns_support = true
  enable_dns_hostnames = true

  tags = {
    Name = "main-vpc"
  }
}

# Create a public subnet
resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "us-west-2a"
  map_public_ip_on_launch = true

  tags = {
    Name = "public-subnet"
  }
}

# Create a private subnet
resource "aws_subnet" "private" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.2.0/24"
  availability_zone = "us-west-2a"

  tags = {
    Name = "private-subnet"
  }
}

# Create an EC2 placement group with clustering strategy
resource "aws_placement_group" "cluster_group" {
  name     = "cluster-placement-group"
  strategy = "cluster"
}

# Create three EC2 instances within the placement group
resource "aws_instance" "clustered_instances" {
  count          = 3
  ami            = "ami-005e54dee72cc1d00" # Example AMI for us-west-2
  instance_type  = "t2.micro"
  placement_group = aws_placement_group.cluster_group.name
  subnet_id      = aws_subnet.private.id

  tags = {
    Name = "clustered-instance-${count.index + 1}"
  }
}