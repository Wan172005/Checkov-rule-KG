provider "aws" {
  region = "us-west-2"
}

# Create a VPC
resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"

  tags = {
    Name = "MainVPC"
  }
}

# Create a Subnet
resource "aws_subnet" "main" {
  vpc_id     = aws_vpc.main.id
  cidr_block = "10.0.1.0/24"
  availability_zone = "us-west-2a"

  tags = {
    Name = "MainSubnet"
  }
}

# Create an EC2 Placement Group
resource "aws_placement_group" "cluster_pg" {
  name     = "cluster-placement-group"
  strategy = "cluster"
}

# Create a Launch Template for EC2 Instances
resource "aws_launch_template" "ec2_template" {
  name = "ec2-launch-template"

  image_id      = "ami-0c55b159cbfafe1f0" # Replace with a valid AMI ID
  instance_type = "t3.micro"

  placement {
    group_name = aws_placement_group.cluster_pg.name
  }

  network_interfaces {
    associate_public_ip_address = true
    subnet_id                   = aws_subnet.main.id
  }

  tags = {
    Name = "ClusteredInstance"
  }
}

# Create 3 EC2 Instances using the Launch Template
resource "aws_instance" "clustered_instances" {
  count = 3

  ami           = aws_launch_template.ec2_template.image_id
  instance_type = aws_launch_template.ec2_template.instance_type

  placement_group = aws_placement_group.cluster_pg.name
  subnet_id       = aws_subnet.main.id

  tags = {
    Name = "ClusteredInstance-${count.index + 1}"
  }
}