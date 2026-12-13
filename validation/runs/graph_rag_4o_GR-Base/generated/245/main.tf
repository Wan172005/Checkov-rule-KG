provider "aws" {
  region = "us-east-1"
}

# Custom Parameter Group for the Neptune Cluster
resource "aws_neptune_cluster_parameter_group" "cluster_pg" {
  name        = "custom-cluster-pg"
  family      = "neptune1"
  description = "Custom parameter group for Neptune cluster"

  parameter {
    name  = "neptune_enable_audit_log"
    value = "1"
  }
}

# Custom Parameter Group for the Neptune Instance
resource "aws_neptune_parameter_group" "instance_pg" {
  name        = "custom-instance-pg"
  family      = "neptune1"
  description = "Custom parameter group for Neptune instance"

  parameter {
    name  = "neptune_query_timeout"
    value = "300000"
  }
}

# Security Group to Allow Connections from a Specific Subnet
resource "aws_security_group" "neptune_sg" {
  name        = "neptune-sg"
  description = "Allow connections to Neptune instance from example subnet"

  ingress {
    from_port   = 8182
    to_port     = 8182
    protocol    = "tcp"
    cidr_blocks = ["10.0.1.0/24"] # Example subnet CIDR block
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# Neptune Subnet Group
resource "aws_neptune_subnet_group" "neptune_subnet_group" {
  name       = "neptune-subnet-group"
  subnet_ids = ["subnet-0123456789abcdef0", "subnet-0fedcba9876543210"] # Replace with actual subnet IDs
}

# Neptune Cluster
resource "aws_neptune_cluster" "neptune_cluster" {
  cluster_identifier                  = "neptune-cluster-demo"
  engine                              = "neptune"
  backup_retention_period             = 5
  preferred_backup_window             = "07:00-09:00"
  skip_final_snapshot                 = true
  iam_database_authentication_enabled = true
  apply_immediately                   = true
  neptune_cluster_parameter_group_name = aws_neptune_cluster_parameter_group.cluster_pg.name
  neptune_subnet_group_name           = aws_neptune_subnet_group.neptune_subnet_group.name
  vpc_security_group_ids              = [aws_security_group.neptune_sg.id]
}

# Neptune Cluster Instance
resource "aws_neptune_cluster_instance" "neptune_instance" {
  cluster_identifier                  = aws_neptune_cluster.neptune_cluster.id
  instance_class                      = "db.r5.large"
  engine                              = "neptune"
  apply_immediately                   = true
  neptune_parameter_group_name        = aws_neptune_parameter_group.instance_pg.name
  neptune_subnet_group_name           = aws_neptune_subnet_group.neptune_subnet_group.name
}