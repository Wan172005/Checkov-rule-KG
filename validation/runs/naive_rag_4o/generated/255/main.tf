provider "aws" {
  region = "us-west-2"
}

resource "aws_vpc" "main" {
  cidr_block = "10.1.0.0/16"

  tags = {
    Name = "example-vpc"
  }
}

resource "aws_subnet" "subnet_a" {
  cidr_block        = "10.1.1.0/24"
  availability_zone = "us-west-2a"
  vpc_id            = aws_vpc.main.id

  tags = {
    Name = "example-subnet-a"
  }
}

resource "aws_subnet" "subnet_b" {
  cidr_block        = "10.1.2.0/24"
  availability_zone = "us-west-2b"
  vpc_id            = aws_vpc.main.id

  tags = {
    Name = "example-subnet-b"
  }
}

resource "aws_redshift_subnet_group" "redshift_subnet_group" {
  name       = "example-redshift-subnet-group"
  subnet_ids = [aws_subnet.subnet_a.id, aws_subnet.subnet_b.id]

  tags = {
    environment = "Production"
  }
}

resource "aws_redshift_cluster" "redshift_cluster" {
  cluster_identifier = "example-redshift-cluster"
  node_type          = "dc2.large"
  master_username    = "admin"
  master_password    = "Password123!"
  cluster_type       = "single-node"
  db_name            = "exampledb"
  iam_roles          = []

  tags = {
    Name = "example-redshift-cluster"
  }
}

resource "aws_security_group" "redshift_sg" {
  name        = "redshift-security-group"
  description = "Security group for Redshift endpoint access"
  vpc_id      = aws_vpc.main.id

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
    Name = "redshift-security-group"
  }
}

resource "aws_redshift_endpoint_access" "redshift_endpoint_access" {
  cluster_identifier  = aws_redshift_cluster.redshift_cluster.cluster_identifier
  endpoint_name       = "example-redshift-endpoint"
  subnet_group_name   = aws_redshift_subnet_group.redshift_subnet_group.name
  vpc_security_group_ids = [aws_security_group.redshift_sg.id]

  tags = {
    Name = "example-redshift-endpoint-access"
  }
}