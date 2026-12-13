provider "aws" {
  region = "us-east-1"
}

resource "aws_neptune_parameter_group" "custom_pg" {
  name        = "custom-neptune-parameter-group"
  family      = "neptune1"
  description = "Custom parameter group for Neptune cluster"

  parameter {
    name  = "neptune_query_timeout"
    value = "60000"
  }
}

resource "aws_subnet" "example_subnet_1" {
  vpc_id                  = "vpc-12345678" # Replace with your VPC ID
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "us-east-1a"
  map_public_ip_on_launch = false
}

resource "aws_subnet" "example_subnet_2" {
  vpc_id                  = "vpc-12345678" # Replace with your VPC ID
  cidr_block              = "10.0.2.0/24"
  availability_zone       = "us-east-1b"
  map_public_ip_on_launch = false
}

resource "aws_neptune_subnet_group" "neptune_subnet_group" {
  name       = "neptune-subnet-group"
  subnet_ids = [aws_subnet.example_subnet_1.id, aws_subnet.example_subnet_2.id]

  tags = {
    Name = "NeptuneSubnetGroup"
  }
}

resource "aws_neptune_cluster" "neptune_cluster" {
  cluster_identifier                 = "example-neptune-cluster"
  engine_version                     = "1.0.4.1"
  neptune_subnet_group_name          = aws_neptune_subnet_group.neptune_subnet_group.name
  neptune_cluster_parameter_group_name = aws_neptune_parameter_group.custom_pg.name
  storage_encrypted                  = true
  deletion_protection                = false

  tags = {
    Name = "ExampleNeptuneCluster"
  }
}

resource "aws_neptune_cluster_instance" "neptune_instance" {
  cluster_identifier          = aws_neptune_cluster.neptune_cluster.cluster_identifier
  instance_class              = "db.r5.large"
  neptune_parameter_group_name = aws_neptune_parameter_group.custom_pg.name
  publicly_accessible         = false

  tags = {
    Name = "ExampleNeptuneInstance"
  }
}