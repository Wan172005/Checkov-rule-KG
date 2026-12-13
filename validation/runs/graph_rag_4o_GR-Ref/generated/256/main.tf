provider "aws" {
  region = "us-west-2"
}

# Create a VPC
resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"

  tags = {
    Name = "main-vpc"
  }
}

# Create two subnets in the VPC
resource "aws_subnet" "subnet1" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.1.0/24"
  availability_zone = "us-west-2a"

  tags = {
    Name = "subnet-1"
  }
}

resource "aws_subnet" "subnet2" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.2.0/24"
  availability_zone = "us-west-2b"

  tags = {
    Name = "subnet-2"
  }
}

# Create a Redshift Subnet Group
resource "aws_redshift_subnet_group" "redshift_subnet_group" {
  name       = "redshift-subnet-group"
  subnet_ids = [aws_subnet.subnet1.id, aws_subnet.subnet2.id]

  tags = {
    environment = "production"
  }
}

# Create a Redshift Cluster
resource "aws_redshift_cluster" "redshift_cluster" {
  cluster_identifier          = "redshift-cluster"
  database_name               = "exampledb"
  master_username             = "adminuser"
  master_password             = "Admin1234" # Ensure this meets security requirements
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

  tags = {
    Name = "redshift-endpoint-access"
  }
}