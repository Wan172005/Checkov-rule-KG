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

# Create two subnets
resource "aws_subnet" "subnet_a" {
  cidr_block        = "10.0.1.0/24"
  availability_zone = "us-west-2a"
  vpc_id            = aws_vpc.example_vpc.id

  tags = {
    Name = "example-subnet-a"
  }
}

resource "aws_subnet" "subnet_b" {
  cidr_block        = "10.0.2.0/24"
  availability_zone = "us-west-2b"
  vpc_id            = aws_vpc.example_vpc.id

  tags = {
    Name = "example-subnet-b"
  }
}

# Create a Redshift Subnet Group
resource "aws_redshift_subnet_group" "example_subnet_group" {
  name       = "example-subnet-group"
  subnet_ids = [aws_subnet.subnet_a.id, aws_subnet.subnet_b.id]

  tags = {
    environment = "Production"
  }
}

# Create a Redshift Cluster
resource "aws_redshift_cluster" "example_cluster" {
  cluster_identifier = "example-redshift-cluster"
  database_name      = "exampledb"
  master_username    = "adminuser"
  master_password    = "AdminPass123"
  node_type          = "dc2.large"
  cluster_type       = "single-node"
  cluster_subnet_group_name = aws_redshift_subnet_group.example_subnet_group.name

  tags = {
    Name = "example-redshift-cluster"
  }
}

# Create Redshift Endpoint Access
resource "aws_redshift_endpoint_access" "example_endpoint_access" {
  cluster_identifier = aws_redshift_cluster.example_cluster.cluster_identifier
  endpoint_name      = "example-endpoint"
  subnet_group_name  = aws_redshift_subnet_group.example_subnet_group.name

  vpc_security_group_ids = [] # Add security group IDs if needed
}