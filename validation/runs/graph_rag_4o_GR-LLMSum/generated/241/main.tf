provider "aws" {
  region = "us-east-1"
}

# Create a custom Neptune cluster parameter group
resource "aws_neptune_cluster_parameter_group" "custom" {
  name        = "custom-neptune-cluster-parameter-group"
  family      = "neptune1"
  description = "Custom parameter group for Neptune cluster"

  parameter {
    name  = "neptune_query_timeout"
    value = "300000"
  }
}

# Create a Neptune subnet group
resource "aws_neptune_subnet_group" "default" {
  name       = "neptune-subnet-group"
  subnet_ids = ["subnet-12345678", "subnet-87654321"] # Replace with your actual subnet IDs

  tags = {
    Name = "neptune-subnet-group"
  }
}

# Create the Neptune cluster
resource "aws_neptune_cluster" "default" {
  cluster_identifier                  = "neptune-cluster-demo"
  engine                              = "neptune"
  backup_retention_period             = 5
  preferred_backup_window             = "07:00-09:00"
  skip_final_snapshot                 = true
  iam_database_authentication_enabled = true
  apply_immediately                   = true
  neptune_cluster_parameter_group_name = aws_neptune_cluster_parameter_group.custom.name
  neptune_subnet_group_name           = aws_neptune_subnet_group.default.name
}

# Create Neptune cluster instances
resource "aws_neptune_cluster_instance" "default" {
  count              = 2
  cluster_identifier = aws_neptune_cluster.default.id
  instance_class     = "db.r4.large"
  apply_immediately  = true
  neptune_subnet_group_name = aws_neptune_subnet_group.default.name

  tags = {
    Name = "neptune-cluster-instance-${count.index + 1}"
  }
}