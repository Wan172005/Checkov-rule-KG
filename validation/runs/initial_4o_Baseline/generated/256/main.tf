provider "aws" {
  region = "us-east-1"
}

resource "aws_vpc" "redshift_vpc" {
  cidr_block = "10.0.0.0/16"
}

resource "aws_subnet" "subnet_a" {
  vpc_id                  = aws_vpc.redshift_vpc.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "us-east-1a"
}

resource "aws_subnet" "subnet_b" {
  vpc_id                  = aws_vpc.redshift_vpc.id
  cidr_block              = "10.0.2.0/24"
  availability_zone       = "us-east-1b"
}

resource "aws_iam_role" "redshift_role" {
  name               = "redshift-role"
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

resource "aws_redshift_cluster" "example" {
  cluster_identifier = "example-cluster"
  database_name      = "exampledb"
  master_username     = "admin"
  master_password     = "Admin12345!"
  node_type           = "dc2.large"
  cluster_type        = "multi-node"
  number_of_nodes     = 2

  vpc_security_group_ids = [aws_security_group.redshift_sg.id]
  skip_final_snapshot     = true
  iam_roles               = [aws_iam_role.redshift_role.arn]

  endpoint                = "redshift-cluster.us-east-1.redshift.amazonaws.com"
}

resource "aws_security_group" "redshift_sg" {
  name        = "redshift_sg"
  vpc_id      = aws_vpc.redshift_vpc.id
}

resource "aws_security_group_rule" "allow_redshift_access" {
  type              = "ingress"
  from_port        = 5439
  to_port          = 5439
  protocol         = "tcp"
  security_group_id = aws_security_group.redshift_sg.id
  cidr_blocks      = ["10.0.0.0/16"]
}