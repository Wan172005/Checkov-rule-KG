provider "aws" {
  region = "us-east-1"
}

# Create a VPC
resource "aws_vpc" "example" {
  cidr_block = "10.0.0.0/16"
  tags = {
    Name = "example-vpc"
  }
}

# Create a subnet
resource "aws_subnet" "example" {
  vpc_id                  = aws_vpc.example.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "us-east-1a"
  map_public_ip_on_launch = false
  tags = {
    Name = "example-subnet"
  }
}

# Create a Neptune subnet group
resource "aws_neptune_subnet_group" "example" {
  name       = "example-neptune-subnet-group"
  subnet_ids = [aws_subnet.example.id]
  tags = {
    Name = "example-neptune-subnet-group"
  }
}

# Create a custom parameter group for the Neptune cluster
resource "aws_neptune_cluster_parameter_group" "cluster_pg" {
  name        = "custom-cluster-parameter-group"
  family      = "neptune1"
  description = "Custom parameter group for Neptune cluster"

  parameter {
    name  = "neptune_enable_audit_log"
    value = "1"
  }
}

# Create a custom parameter group for the Neptune instance
resource "aws_neptune_parameter_group" "instance_pg" {
  name        = "custom-instance-parameter-group"
  family      = "neptune1"
  description = "Custom parameter group for Neptune instance"

  parameter {
    name  = "neptune_query_timeout"
    value = "120000"
  }
}

# Create the Neptune cluster
resource "aws_neptune_cluster" "example" {
  cluster_identifier                  = "example-neptune-cluster"
  engine                              = "neptune"
  backup_retention_period             = 5
  preferred_backup_window             = "07:00-09:00"
  skip_final_snapshot                 = true
  iam_database_authentication_enabled = true
  apply_immediately                   = true
  neptune_cluster_parameter_group_name = aws_neptune_cluster_parameter_group.cluster_pg.name
  neptune_subnet_group_name           = aws_neptune_subnet_group.example.name
}

# Create a Neptune cluster instance
resource "aws_neptune_cluster_instance" "example" {
  cluster_identifier         = aws_neptune_cluster.example.id
  instance_class             = "db.r5.large"
  engine                     = "neptune"
  apply_immediately          = true
  neptune_parameter_group_name = aws_neptune_parameter_group.instance_pg.name
  neptune_subnet_group_name  = aws_neptune_subnet_group.example.name
  publicly_accessible        = false
}