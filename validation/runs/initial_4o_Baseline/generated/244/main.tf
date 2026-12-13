provider "aws" {
  region = "us-east-1"
}

resource "aws_neptune_parameter_group" "custom_parameter_group" {
  name        = "custom-neptune-parameter-group"
  family      = "neptune1"
  description = "Custom parameter group for AWS Neptune"

  parameter {
    name  = "neptune_export_parallelism"
    value = "4"
  }
}

resource "aws_neptune_cluster" "neptune_cluster" {
  cluster_identifier = "example-neptune-cluster"
  engine            = "neptune"
  engine_version    = "1.2.0.0"
  backup_retention_period = 7
  preferred_backup_window   = "07:00-07:30"
  preferred_maintenance_window = "sun:06:00-sun:06:30"
  neptune_parameter_group_name = aws_neptune_parameter_group.custom_parameter_group.name

  tags = {
    Name = "example-neptune-cluster"
  }
}

resource "aws_neptune_cluster_instance" "neptune_instance" {
  cluster_identifier = aws_neptune_cluster.neptune_cluster.id
  instance_class     = "db.r5.large"
  engine            = "neptune"
  neptune_parameter_group_name = aws_neptune_parameter_group.custom_parameter_group.name

  tags = {
    Name = "example-neptune-instance"
  }
}