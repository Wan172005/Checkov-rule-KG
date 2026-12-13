provider "aws" {
  region = "us-east-1"
}

resource "aws_vpc" "neptune_vpc" {
  cidr_block = "10.0.0.0/16"
  tags = {
    Name = "neptune-vpc"
  }
}

resource "aws_subnet" "neptune_subnet" {
  count             = 2
  vpc_id            = aws_vpc.neptune_vpc.id
  cidr_block        = cidrsubnet(aws_vpc.neptune_vpc.cidr_block, 8, count.index)
  availability_zone = data.aws_availability_zones.available.names[count.index]
  tags = {
    Name = "neptune-subnet-${count.index}"
  }
}

data "aws_availability_zones" "available" {}

resource "aws_security_group" "neptune_sg" {
  vpc_id = aws_vpc.neptune_vpc.id

  ingress {
    from_port   = 8182
    to_port     = 8182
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
    Name = "neptune-sg"
  }
}

resource "aws_neptune_subnet_group" "neptune_subnet_group" {
  name       = "neptune-subnet-group"
  subnet_ids = aws_subnet.neptune_subnet[*].id
  tags = {
    Name = "neptune-subnet-group"
  }
}

resource "aws_neptune_parameter_group" "custom_pg" {
  name        = "custom-neptune-pg"
  family      = "neptune1"
  description = "Custom parameter group for Neptune"

  parameter {
    name  = "neptune_query_timeout"
    value = "60000"
  }
}

resource "aws_neptune_cluster" "neptune_cluster" {
  cluster_identifier                  = "neptune-cluster"
  neptune_subnet_group_name           = aws_neptune_subnet_group.neptune_subnet_group.name
  neptune_cluster_parameter_group_name = aws_neptune_parameter_group.custom_pg.name
  storage_encrypted                   = true
  vpc_security_group_ids              = [aws_security_group.neptune_sg.id]
  deletion_protection                 = false
  tags = {
    Name = "neptune-cluster"
  }
}

resource "aws_neptune_cluster_instance" "neptune_instance" {
  count                              = 1
  cluster_identifier                = aws_neptune_cluster.neptune_cluster.cluster_identifier
  instance_class                    = "db.r5.large"
  neptune_parameter_group_name      = aws_neptune_parameter_group.custom_pg.name
  publicly_accessible               = false
  preferred_backup_window           = "04:00-09:00"
  preferred_maintenance_window      = "Mon:00:00-Mon:03:00"
  tags = {
    Name = "neptune-instance-${count.index}"
  }
}