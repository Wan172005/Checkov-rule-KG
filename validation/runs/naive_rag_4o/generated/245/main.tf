provider "aws" {
  region = "us-east-1"
}

resource "aws_vpc" "example" {
  cidr_block = "10.0.0.0/16"
}

resource "aws_subnet" "example" {
  vpc_id                  = aws_vpc.example.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "us-east-1a"
  map_public_ip_on_launch = false
}

resource "aws_security_group" "neptune_sg" {
  name        = "neptune-security-group"
  description = "Allow access to Neptune instance from example subnet"
  vpc_id      = aws_vpc.example.id

  ingress {
    from_port   = 8182
    to_port     = 8182
    protocol    = "tcp"
    cidr_blocks = [aws_subnet.example.cidr_block]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_neptune_cluster_parameter_group" "custom_cluster_pg" {
  name        = "custom-cluster-parameter-group"
  family      = "neptune1"
  description = "Custom cluster parameter group for Neptune"

  parameter {
    name  = "neptune_query_timeout"
    value = "20"
  }
}

resource "aws_neptune_parameter_group" "custom_instance_pg" {
  name        = "custom-instance-parameter-group"
  family      = "neptune1"
  description = "Custom instance parameter group for Neptune"

  parameter {
    name  = "neptune_query_timeout"
    value = "15"
  }
}

resource "aws_neptune_subnet_group" "example" {
  name       = "neptune-subnet-group"
  subnet_ids = [aws_subnet.example.id]
}

resource "aws_neptune_cluster" "example" {
  cluster_identifier                  = "example-neptune-cluster"
  engine                              = "neptune"
  engine_version                      = "1.2.0.0"
  neptune_subnet_group_name           = aws_neptune_subnet_group.example.name
  neptune_cluster_parameter_group_name = aws_neptune_cluster_parameter_group.custom_cluster_pg.name
  storage_encrypted                   = true
  deletion_protection                 = false
  vpc_security_group_ids              = [aws_security_group.neptune_sg.id]

  tags = {
    Name = "example-neptune-cluster"
  }
}

resource "aws_neptune_cluster_instance" "example" {
  cluster_identifier                  = aws_neptune_cluster.example.cluster_identifier
  instance_class                      = "db.r5.large"
  neptune_parameter_group_name        = aws_neptune_parameter_group.custom_instance_pg.name
  publicly_accessible                 = false
  preferred_backup_window             = "04:00-09:00"
  preferred_maintenance_window        = "Mon:00:00-Mon:03:00"

  tags = {
    Name = "example-neptune-instance"
  }
}