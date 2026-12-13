provider "aws" {
  region = "us-west-2"
}

# Create a VPC
resource "aws_vpc" "redshift_vpc" {
  cidr_block = "10.0.0.0/16"

  tags = {
    Name = "redshift-vpc"
  }
}

# Create two subnets
resource "aws_subnet" "subnet_a" {
  cidr_block        = "10.0.1.0/24"
  availability_zone = "us-west-2a"
  vpc_id            = aws_vpc.redshift_vpc.id

  tags = {
    Name = "redshift-subnet-a"
  }
}

resource "aws_subnet" "subnet_b" {
  cidr_block        = "10.0.2.0/24"
  availability_zone = "us-west-2b"
  vpc_id            = aws_vpc.redshift_vpc.id

  tags = {
    Name = "redshift-subnet-b"
  }
}

# Create a Redshift Subnet Group
resource "aws_redshift_subnet_group" "redshift_subnet_group" {
  name       = "redshift-subnet-group"
  subnet_ids = [aws_subnet.subnet_a.id, aws_subnet.subnet_b.id]

  tags = {
    environment = "production"
  }
}

# Create a Redshift Cluster
resource "aws_redshift_cluster" "redshift_cluster" {
  cluster_identifier          = "redshift-cluster"
  database_name               = "mydatabase"
  master_username             = "adminuser"
  master_password             = "SecurePass123"
  node_type                   = "dc2.large"
  cluster_type                = "single-node"
  cluster_subnet_group_name   = aws_redshift_subnet_group.redshift_subnet_group.name
  publicly_accessible         = false
  enhanced_vpc_routing        = true

  tags = {
    Name = "redshift-cluster"
  }
}

# Create Redshift Endpoint Access
resource "aws_redshift_endpoint_access" "redshift_endpoint_access" {
  cluster_identifier = aws_redshift_cluster.redshift_cluster.cluster_identifier
  endpoint_name      = "redshift-endpoint"
  subnet_group_name  = aws_redshift_subnet_group.redshift_subnet_group.name

  vpc_security_group_ids = [] # Add security group IDs if needed
}