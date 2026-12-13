provider "aws" {
  region = "us-west-2"
}

# Create a VPC
resource "aws_vpc" "example" {
  cidr_block = "10.0.0.0/16"

  tags = {
    Name = "example-vpc"
  }
}

# Create two subnets in different availability zones
resource "aws_subnet" "subnet1" {
  cidr_block        = "10.0.1.0/24"
  availability_zone = "us-west-2a"
  vpc_id            = aws_vpc.example.id

  tags = {
    Name = "example-subnet-1"
  }
}

resource "aws_subnet" "subnet2" {
  cidr_block        = "10.0.2.0/24"
  availability_zone = "us-west-2b"
  vpc_id            = aws_vpc.example.id

  tags = {
    Name = "example-subnet-2"
  }
}

# Create a Redshift Subnet Group
resource "aws_redshift_subnet_group" "example" {
  name       = "example-subnet-group"
  subnet_ids = [aws_subnet.subnet1.id, aws_subnet.subnet2.id]

  tags = {
    Name = "example-redshift-subnet-group"
  }
}

# Create a Redshift Cluster
resource "aws_redshift_cluster" "example" {
  cluster_identifier = "example-redshift-cluster"
  database_name      = "exampledb"
  master_username    = "adminuser"
  master_password    = "StrongPassword123"
  node_type          = "dc2.large"
  cluster_type       = "single-node"
  cluster_subnet_group_name = aws_redshift_subnet_group.example.name

  tags = {
    Name = "example-redshift-cluster"
  }
}

# Create Redshift Endpoint Access
resource "aws_redshift_endpoint_access" "example" {
  cluster_identifier = aws_redshift_cluster.example.cluster_identifier
  endpoint_name      = "example-endpoint"
  subnet_group_name  = aws_redshift_subnet_group.example.name
}