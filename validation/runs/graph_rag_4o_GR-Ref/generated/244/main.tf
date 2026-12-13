provider "aws" {
  region = "us-east-1"
}

# Security Group for Neptune Cluster
resource "aws_security_group" "neptune_sg" {
  name        = "neptune-security-group"
  description = "Security group for Neptune cluster"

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
    Name = "Neptune Security Group"
  }
}

# Subnet Group for Neptune Cluster
resource "aws_neptune_subnet_group" "neptune_subnet_group" {
  name       = "neptune-subnet-group"
  subnet_ids = ["subnet-12345678", "subnet-87654321"] # Replace with actual subnet IDs

  tags = {
    Name = "Neptune Subnet Group"
  }
}

# Custom Cluster Parameter Group
resource "aws_neptune_cluster_parameter_group" "custom_cluster_pg" {
  family      = "neptune1"
  name        = "custom-cluster-parameter-group"
  description = "Custom cluster parameter group for Neptune"

  parameter {
    name  = "neptune_enable_audit_log"
    value = "1"
  }
}

# Custom Instance Parameter Group
resource "aws_neptune_parameter_group" "custom_instance_pg" {
  family = "neptune1"
  name   = "custom-instance-parameter-group"

  parameter {
    name  = "neptune_query_timeout"
    value = "30"
  }
}

# Neptune Cluster
resource "aws_neptune_cluster" "neptune_cluster" {
  cluster_identifier                  = "neptune-cluster"
  engine                              = "neptune"
  backup_retention_period             = 5
  preferred_backup_window             = "07:00-09:00"
  skip_final_snapshot                 = true
  iam_database_authentication_enabled = true
  apply_immediately                   = true
  neptune_cluster_parameter_group_name = aws_neptune_cluster_parameter_group.custom_cluster_pg.name
  vpc_security_group_ids              = [aws_security_group.neptune_sg.id]
  neptune_subnet_group_name           = aws_neptune_subnet_group.neptune_subnet_group.name

  tags = {
    Name = "Neptune Cluster"
  }
}

# Neptune Cluster Instance
resource "aws_neptune_cluster_instance" "neptune_instance" {
  count              = 1
  cluster_identifier = aws_neptune_cluster.neptune_cluster.id
  instance_class     = "db.r5.large"
  apply_immediately  = true
  neptune_parameter_group_name = aws_neptune_parameter_group.custom_instance_pg.name
  neptune_subnet_group_name    = aws_neptune_subnet_group.neptune_subnet_group.name

  tags = {
    Name = "Neptune Instance"
  }
}