provider "aws" {
  region = "us-west-2"
}

resource "aws_neptune_cluster_parameter_group" "example" {
  name        = "my-neptune-parameter-group"
  family      = "neptune1"
  description = "Custom parameter group for Neptune"

  parameter {
    name  = "neptune_query_timeout"
    value = "60"
  }
}

resource "aws_vpc" "example" {
  cidr_block = "10.0.0.0/16"
}

resource "aws_subnet" "example_1" {
  vpc_id     = aws_vpc.example.id
  cidr_block = "10.0.1.0/24"
}

resource "aws_subnet" "example_2" {
  vpc_id     = aws_vpc.example.id
  cidr_block = "10.0.2.0/24"
}

resource "aws_neptune_cluster" "example" {
  cluster_identifier          = "my-neptune-cluster"
  engine                     = "neptune"
  iam_database_authentication_enabled = false
  neptune_cluster_parameter_group_name = aws_neptune_cluster_parameter_group.example.name

  skip_final_snapshot = true
}

resource "aws_neptune_cluster_instance" "example" {
  count               = 2
  cluster_identifier  = aws_neptune_cluster.example.id
  instance_class      = "db.r5.large"
}

resource "aws_security_group" "example" {
  vpc_id = aws_vpc.example.id

  ingress {
    from_port   = 8182
    to_port     = 8182
    protocol    = "tcp"
    cidr_blocks = [
      aws_subnet.example_1.cidr_block,
      aws_subnet.example_2.cidr_block
    ]
  }
}

resource "aws_db_subnet_group" "example" {
  name       = "my-neptune-subnet-group"
  subnet_ids = [aws_subnet.example_1.id, aws_subnet.example_2.id]
  tags = {
    Name = "My DB Subnet Group"
  }
}