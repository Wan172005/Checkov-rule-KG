provider "aws" {
  region = "us-east-1"
}

# Custom Cluster Parameter Group
resource "aws_neptune_cluster_parameter_group" "custom_cluster_pg" {
  name        = "custom-cluster-parameter-group"
  family      = "neptune1"
  description = "Custom parameter group for Neptune cluster"

  parameter {
    name  = "neptune_query_timeout"
    value = "60000"
  }
}

# Custom Instance Parameter Group
resource "aws_neptune_parameter_group" "custom_instance_pg" {
  name        = "custom-instance-parameter-group"
  family      = "neptune1"
  description = "Custom parameter group for Neptune instance"

  parameter {
    name  = "neptune_query_timeout"
    value = "60000"
  }
}

# Neptune Cluster
resource "aws_neptune_cluster" "default" {
  cluster_identifier                  = "neptune-cluster-demo"
  engine                              = "neptune"
  backup_retention_period             = 5
  preferred_backup_window             = "07:00-09:00"
  skip_final_snapshot                 = true
  iam_database_authentication_enabled = true
  apply_immediately                   = true
  neptune_cluster_parameter_group_name = aws_neptune_cluster_parameter_group.custom_cluster_pg.name
}

# Neptune Cluster Instance
resource "aws_neptune_cluster_instance" "example" {
  count                               = 1
  cluster_identifier                  = aws_neptune_cluster.default.id
  engine                              = "neptune"
  instance_class                      = "db.r4.large"
  apply_immediately                   = true
  neptune_parameter_group_name        = aws_neptune_parameter_group.custom_instance_pg.name
}