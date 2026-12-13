provider "aws" {
  region = "us-east-1"
}

# Create a VPC
resource "aws_vpc" "main" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "MainVPC"
  }
}

# Create an Internet Gateway
resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "MainInternetGateway"
  }
}

# Create a public subnet
resource "aws_subnet" "public" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.1.0/24"
  map_public_ip_on_launch = true
  availability_zone = "us-east-1a"

  tags = {
    Name = "PublicSubnet"
  }
}

# Create a private subnet
resource "aws_subnet" "private" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.2.0/24"
  map_public_ip_on_launch = false
  availability_zone = "us-east-1a"

  tags = {
    Name = "PrivateSubnet"
  }
}

# Create a NAT Gateway
resource "aws_eip" "nat" {
  vpc = true

  tags = {
    Name = "NATGatewayEIP"
  }
}

resource "aws_nat_gateway" "main" {
  allocation_id = aws_eip.nat.id
  subnet_id     = aws_subnet.public.id

  tags = {
    Name = "MainNATGateway"
  }
}

# Create a route table for the public subnet
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "PublicRouteTable"
  }
}

resource "aws_route" "public_internet_access" {
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.main.id
}

resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}

# Create a route table for the private subnet
resource "aws_route_table" "private" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "PrivateRouteTable"
  }
}

resource "aws_route" "private_nat_access" {
  route_table_id         = aws_route_table.private.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.main.id
}

resource "aws_route_table_association" "private" {
  subnet_id      = aws_subnet.private.id
  route_table_id = aws_route_table.private.id
}

# Create a security group for EC2 instances
resource "aws_security_group" "ec2" {
  vpc_id = aws_vpc.main.id

  ingress {
    from_port   = 22
    to_port     = 22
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
    Name = "EC2SecurityGroup"
  }
}

# Create an EC2 placement group for clustering
resource "aws_placement_group" "cluster" {
  name     = "ClusterPlacementGroup"
  strategy = "cluster"
}

# Create EC2 instances within the placement group
data "aws_ami" "ubuntu" {
  most_recent = true

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  owners = ["099720109477"] # Canonical
}

resource "aws_instance" "ec2_1" {
  ami               = data.aws_ami.ubuntu.id
  instance_type     = "t3.micro"
  placement_group   = aws_placement_group.cluster.name
  subnet_id         = aws_subnet.private.id
  security_groups   = [aws_security_group.ec2.name]
  key_name          = "my-key-pair"

  tags = {
    Name = "EC2Instance1"
  }
}

resource "aws_instance" "ec2_2" {
  ami               = data.aws_ami.ubuntu.id
  instance_type     = "t3.micro"
  placement_group   = aws_placement_group.cluster.name
  subnet_id         = aws_subnet.private.id
  security_groups   = [aws_security_group.ec2.name]
  key_name          = "my-key-pair"

  tags = {
    Name = "EC2Instance2"
  }
}

resource "aws_instance" "ec2_3" {
  ami               = data.aws_ami.ubuntu.id
  instance_type     = "t3.micro"
  placement_group   = aws_placement_group.cluster.name
  subnet_id         = aws_subnet.private.id
  security_groups   = [aws_security_group.ec2.name]
  key_name          = "my-key-pair"

  tags = {
    Name = "EC2Instance3"
  }
}