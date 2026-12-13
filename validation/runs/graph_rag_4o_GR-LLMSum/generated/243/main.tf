provider "aws" {
  region = "us-east-1"
}

# Create a custom Neptune parameter group
resource "aws_neptune_parameter_group" "custom" {
  name        = "custom-neptune-parameter-group"
  family      = "neptune1"
  description = "Custom parameter group for Neptune cluster"

  parameter {
    name  = "neptune_query_timeout"
    value = "120000"
  }
}

# Create a Neptune subnet group
resource "aws_neptune_subnet_group" "example" {
  name       = "neptune-subnet-group"
  subnet_ids = ["subnet-12345678", "subnet-87654321"] # Replace with actual subnet IDs
}

# Create a security group to restrict access
resource "aws_security_group" "neptune_sg" {
  name        = "neptune-security-group"
  description = "Security group for Neptune cluster"
  vpc_id      = "vpc-12345678" # Replace with actual VPC ID

  ingress {
    from_port   = 8182
    to_port     = 8182
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/16"] # Replace with actual CIDR blocks
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# Create the Neptune cluster
resource "aws_neptune_cluster" "example" {
  cluster_identifier                  = "neptune-cluster-demo"
  engine                              = "neptune"
  backup_retention_period             = 5
  preferred_backup_window             = "07:00-09:00"
  skip_final_snapshot                 = true
  iam_database_authentication_enabled = true
  apply_immediately                   = true
  neptune_subnet_group_name           = aws_neptune_subnet_group.example.name
  vpc_security_group_ids              = [aws_security_group.neptune_sg.id]
  neptune_cluster_parameter_group_name = aws_neptune_parameter_group.custom.name
}

# Create Neptune cluster instances
resource "aws_neptune_cluster_instance" "example" {
  count              = 2
  cluster_identifier = aws_neptune_cluster.example.id
  instance_class     = "db.r4.large"
  apply_immediately  = true
}