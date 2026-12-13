provider "aws" {
  region = "us-east-1"
}

resource "aws_vpc" "my_vpc" {
  cidr_block = "10.0.0.0/16"

  tags = {
    Name = "my_vpc"
  }
}

resource "aws_subnet" "subnet_a" {
  vpc_id                  = aws_vpc.my_vpc.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "us-east-1a"

  tags = {
    Name = "subnet_a"
  }
}

resource "aws_subnet" "subnet_b" {
  vpc_id                  = aws_vpc.my_vpc.id
  cidr_block              = "10.0.2.0/24"
  availability_zone       = "us-east-1b"

  tags = {
    Name = "subnet_b"
  }
}

resource "aws_redshift_subnet_group" "my_redshift_subnet_group" {
  name       = "my-redshift-subnet-group"
  subnet_ids = [aws_subnet.subnet_a.id, aws_subnet.subnet_b.id]

  tags = {
    Name = "my_redshift_subnet_group"
  }
}

resource "aws_redshift_cluster" "my_redshift_cluster" {
  cluster_identifier = "my-redshift-cluster"
  node_type         = "dc2.large"
  database_name     = "mydatabase"
  master_username    = "myuser"
  master_user_password = "mypassword"
  cluster_type      = "single-node"
  iam_role_arn     = aws_iam_role.redshift_role.arn
  subnet_group_name = aws_redshift_subnet_group.my_redshift_subnet_group.name

  tags = {
    Name = "my_redshift_cluster"
  }
}

resource "aws_iam_role" "redshift_role" {
  name               = "redshift_role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Principal = {
          Service = "redshift.amazonaws.com"
        }
        Effect    = "Allow"
        Sid       = "
      }
    ]
  })
}

resource "aws_redshift_endpoint_access" "my_endpoint_access" {
  cluster_identifier = aws_redshift_cluster.my_redshift_cluster.id
  subnet_group_name  = aws_redshift_subnet_group.my_redshift_subnet_group.name
}