provider "aws" {
  region = "us-east-1"
}

resource "aws_neptune_cluster_parameter_group" "custom_pg" {
  name        = "custom-neptune-parameter-group"
  family      = "neptune1"
  description = "Custom parameter group for Neptune"

  parameter {
    name  = "neptune_query_timeout"
    value = "30"
  }

  parameter {
    name  = "neptune_max_connections"
    value = "100"
  }
}

resource "aws_neptune_cluster" "my_neptune_cluster" {
  cluster_identifier      = "my-neptune-cluster"
  engine                 = "neptune"
  engine_version         = "1.0.5.0"
  backup_retention_period = 7
  preferred_backup_window = "07:00-07:30"
  preferred_maintenance_window = "sun:09:00-sun:09:30"
  db_subnet_group_name    = aws_db_subnet_group.my_subnet_group.name
  cluster_parameter_group_name = aws_neptune_cluster_parameter_group.custom_pg.name
  skip_final_snapshot     = true
}

resource "aws_db_subnet_group" "my_subnet_group" {
  name       = "my-neptune-subnet-group"
  subnet_ids = aws_subnet.my_subnets.*.id

  tags = {
    Name = "My Neptune Subnet Group"
  }
}

resource "aws_vpc" "my_vpc" {
  cidr_block = "10.0.0.0/16"

  tags = {
    Name = "My VPC"
  }
}

resource "aws_subnet" "my_subnets" {
  count             = 2
  vpc_id            = aws_vpc.my_vpc.id
  cidr_block        = "10.0.${count.index}.0/24"
  availability_zone = element(data.aws_availability_zones.available.names, count.index)

  tags = {
    Name = "My Neptune Subnet ${count.index + 1}"
  }
}

data "aws_availability_zones" "available" {}