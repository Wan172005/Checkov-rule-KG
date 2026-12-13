provider "aws" {
  region = "us-east-1"
}

# Create a VPC
resource "aws_vpc" "neptune_vpc" {
  cidr_block = "10.0.0.0/16"
  tags = {
    Name = "neptune-vpc"
  }
}

# Create subnets
resource "aws_subnet" "neptune_subnet" {
  count             = 2
  vpc_id            = aws_vpc.neptune_vpc.id
  cidr_block        = "10.0.${count.index}.0/24"
  availability_zone = data.aws_availability_zones.available.names[count.index]
  tags = {
    Name = "neptune-subnet-${count.index}"
  }
}

# Create a Neptune subnet group
resource "aws_neptune_subnet_group" "neptune_subnet_group" {
  name       = "neptune-subnet-group"
  subnet_ids = aws_subnet.neptune_subnet[*].id
  tags = {
    Name = "neptune-subnet-group"
  }
}

# Create a custom Neptune cluster parameter group
resource "aws_neptune_cluster_parameter_group" "custom_cluster_param_group" {
  name        = "custom-cluster-param-group"
  family      = "neptune1"
  description = "Custom parameter group for Neptune cluster"

  parameter {
    name  = "neptune_query_timeout"
    value = "120000"
  }
}

# Create a custom Neptune instance parameter group
resource "aws_neptune_parameter_group" "custom_instance_param_group" {
  name        = "custom-instance-param-group"
  family      = "neptune1"
  description = "Custom parameter group for Neptune instance"

  parameter {
    name  = "neptune_enable_audit_log"
    value = "1"
  }
}

# Create the Neptune cluster
resource "aws_neptune_cluster" "neptune_cluster" {
  cluster_identifier                  = "neptune-cluster-demo"
  engine                              = "neptune"
  backup_retention_period             = 5
  preferred_backup_window             = "07:00-09:00"
  skip_final_snapshot                 = true
  iam_database_authentication_enabled = true
  apply_immediately                   = true
  neptune_cluster_parameter_group_name = aws_neptune_cluster_parameter_group.custom_cluster_param_group.name
  neptune_subnet_group_name           = aws_neptune_subnet_group.neptune_subnet_group.name
}

# Create the Neptune cluster instance
resource "aws_neptune_cluster_instance" "neptune_instance" {
  cluster_identifier                  = aws_neptune_cluster.neptune_cluster.id
  instance_class                      = "db.r4.large"
  apply_immediately                   = true
  engine                              = "neptune"
  neptune_parameter_group_name        = aws_neptune_parameter_group.custom_instance_param_group.name
}

# Data source for availability zones
data "aws_availability_zones" "available" {}