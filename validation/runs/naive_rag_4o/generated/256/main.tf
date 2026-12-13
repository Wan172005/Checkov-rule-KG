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

# Create a Redshift subnet group
resource "aws_redshift_subnet_group" "redshift_subnet_group" {
  name       = "redshift-subnet-group"
  subnet_ids = [aws_subnet.subnet_a.id, aws_subnet.subnet_b.id]

  tags = {
    environment = "Production"
  }
}

# Create a security group for the Redshift endpoint
resource "aws_security_group" "redshift_endpoint_sg" {
  name        = "redshift-endpoint-sg"
  description = "Security group for Redshift endpoint access"
  vpc_id      = aws_vpc.redshift_vpc.id

  ingress {
    from_port   = 5439
    to_port     = 5439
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
    Name = "redshift-endpoint-sg"
  }
}

# Create a Redshift cluster
resource "aws_redshift_cluster" "redshift_cluster" {
  cluster_identifier   = "redshift-cluster"
  node_type            = "dc2.large"
  number_of_nodes      = 2
  database_name        = "exampledb"
  master_username      = "admin"
  master_password      = "StrongPassword123"
  cluster_type         = "multi-node"
  publicly_accessible  = false
  encrypted            = true
  enhanced_vpc_routing = true
  subnet_group_name    = aws_redshift_subnet_group.redshift_subnet_group.name

  tags = {
    Name = "redshift-cluster"
  }
}

# Create Redshift endpoint access
resource "aws_redshift_endpoint_access" "redshift_endpoint_access" {
  cluster_identifier   = aws_redshift_cluster.redshift_cluster.cluster_identifier
  endpoint_name        = "redshift-endpoint"
  subnet_group_name    = aws_redshift_subnet_group.redshift_subnet_group.name
  vpc_security_group_ids = [aws_security_group.redshift_endpoint_sg.id]

  tags = {
    Name = "redshift-endpoint-access"
  }
}