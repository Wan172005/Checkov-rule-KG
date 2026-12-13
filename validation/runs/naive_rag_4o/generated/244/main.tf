provider "aws" {
  region = "us-east-1"
}

resource "aws_vpc" "example" {
  cidr_block = "10.0.0.0/16"
}

resource "aws_subnet" "example" {
  count             = 2
  vpc_id            = aws_vpc.example.id
  cidr_block        = "10.0.${count.index}.0/24"
  availability_zone = data.aws_availability_zones.available.names[count.index]
}

data "aws_availability_zones" "available" {}

resource "aws_neptune_subnet_group" "example" {
  name       = "neptune-subnet-group"
  subnet_ids = aws_subnet.example[*].id
}

resource "aws_neptune_cluster_parameter_group" "custom_cluster_param_group" {
  name        = "custom-cluster-param-group"
  family      = "neptune1"
  description = "Custom cluster parameter group for Neptune"

  parameter {
    name  = "neptune_query_timeout"
    value = "120000"
  }
}

resource "aws_neptune_parameter_group" "custom_instance_param_group" {
  name        = "custom-instance-param-group"
  family      = "neptune1"
  description = "Custom instance parameter group for Neptune"

  parameter {
    name  = "neptune_query_timeout"
    value = "60000"
  }
}

resource "aws_neptune_cluster" "example" {
  cluster_identifier                  = "neptune-cluster-demo"
  engine                              = "neptune"
  backup_retention_period             = 5
  preferred_backup_window             = "07:00-09:00"
  skip_final_snapshot                 = true
  iam_database_authentication_enabled = true
  apply_immediately                   = true
  neptune_subnet_group_name           = aws_neptune_subnet_group.example.name
  neptune_cluster_parameter_group_name = aws_neptune_cluster_parameter_group.custom_cluster_param_group.name
}

resource "aws_neptune_cluster_instance" "example" {
  cluster_identifier                  = aws_neptune_cluster.example.id
  engine                              = "neptune"
  instance_class                      = "db.r4.large"
  apply_immediately                   = true
  neptune_parameter_group_name        = aws_neptune_parameter_group.custom_instance_param_group.name
}