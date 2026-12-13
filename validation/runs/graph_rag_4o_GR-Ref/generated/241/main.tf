provider "aws" {
  region = "us-east-1"
}

# Neptune Subnet Group
resource "aws_neptune_subnet_group" "default" {
  name       = "neptune-subnet-group"
  subnet_ids = ["subnet-0123456789abcdef0", "subnet-0fedcba9876543210"] # Replace with your subnet IDs

  tags = {
    Name = "Neptune Subnet Group"
  }
}

# Custom Neptune Parameter Group for Instances
resource "aws_neptune_parameter_group" "custom_instance" {
  family = "neptune1"
  name   = "custom-instance-parameter-group"

  parameter {
    name  = "neptune_query_timeout"
    value = "30"
  }

  tags = {
    Name = "Custom Instance Parameter Group"
  }
}

# Custom Neptune Cluster Parameter Group
resource "aws_neptune_cluster_parameter_group" "custom_cluster" {
  family      = "neptune1"
  name        = "custom-cluster-parameter-group"
  description = "Custom Cluster Parameter Group"

  parameter {
    name  = "neptune_enable_audit_log"
    value = "1"
  }

  tags = {
    Name = "Custom Cluster Parameter Group"
  }
}

# Neptune Cluster
resource "aws_neptune_cluster" "default" {
  cluster_identifier                  = "neptune-cluster"
  engine                              = "neptune"
  backup_retention_period             = 7
  preferred_backup_window             = "07:00-09:00"
  skip_final_snapshot                 = true
  iam_database_authentication_enabled = true
  apply_immediately                   = true
  neptune_cluster_parameter_group_name = aws_neptune_cluster_parameter_group.custom_cluster.name
  neptune_subnet_group_name           = aws_neptune_subnet_group.default.name

  tags = {
    Name = "Neptune Cluster"
  }
}

# Neptune Cluster Instance
resource "aws_neptune_cluster_instance" "default" {
  count              = 1
  cluster_identifier = aws_neptune_cluster.default.id
  instance_class     = "db.r5.large"
  apply_immediately  = true
  neptune_parameter_group_name = aws_neptune_parameter_group.custom_instance.name

  tags = {
    Name = "Neptune Cluster Instance"
  }
}