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
resource "aws_subnet" "subnet_a" {
  cidr_block        = "10.0.1.0/24"
  availability_zone = "us-west-2a"
  vpc_id            = aws_vpc.example.id

  tags = {
    Name = "example-subnet-a"
  }
}

resource "aws_subnet" "subnet_b" {
  cidr_block        = "10.0.2.0/24"
  availability_zone = "us-west-2b"
  vpc_id            = aws_vpc.example.id

  tags = {
    Name = "example-subnet-b"
  }
}

# Create a Redshift Subnet Group
resource "aws_redshift_subnet_group" "example" {
  name       = "example-redshift-subnet-group"
  subnet_ids = [aws_subnet.subnet_a.id, aws_subnet.subnet_b.id]

  tags = {
    environment = "example"
  }
}

# Create a Redshift Cluster
resource "aws_redshift_cluster" "example" {
  cluster_identifier = "example-redshift-cluster"
  database_name      = "exampledb"
  master_username    = "adminuser"
  master_password    = "ExamplePass123" # Ensure this meets Redshift password requirements
  node_type          = "dc2.large"
  cluster_type       = "single-node"
  cluster_subnet_group_name = aws_redshift_subnet_group.example.name

  tags = {
    Name = "example-redshift-cluster"
  }
}

# Create a Redshift Endpoint Access
resource "aws_redshift_endpoint_access" "example" {
  cluster_identifier = aws_redshift_cluster.example.cluster_identifier
  endpoint_name      = "example-endpoint"
  subnet_group_name  = aws_redshift_subnet_group.example.name

  tags = {
    Name = "example-endpoint-access"
  }
}