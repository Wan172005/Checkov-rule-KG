provider "aws" {
  region = "us-east-1"
}

# IAM Role for Neptune Cluster
resource "aws_iam_role" "neptune_role" {
  name = "neptune-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Effect    = "Allow"
        Principal = {
          Service = "neptune.amazonaws.com"
        }
      }
    ]
  })
}

# Custom Parameter Group for Neptune Cluster
resource "aws_neptune_parameter_group" "cluster_param_group" {
  family = "neptune1"
  name   = "neptune-cluster-param-group"

  parameter {
    name  = "neptune_query_timeout"
    value = "30"
  }
}

# Custom Parameter Group for Neptune Instance
resource "aws_neptune_parameter_group" "instance_param_group" {
  family = "neptune1"
  name   = "neptune-instance-param-group"

  parameter {
    name  = "neptune_query_timeout"
    value = "25"
  }
}

# Neptune Subnet Group
resource "aws_neptune_subnet_group" "subnet_group" {
  name       = "neptune-subnet-group"
  subnet_ids = ["subnet-12345678", "subnet-87654321"] # Replace with actual subnet IDs

  tags = {
    Name = "Neptune Subnet Group"
  }
}

# Security Group to Allow Connections from Specific Subnet
resource "aws_security_group" "neptune_sg" {
  name        = "neptune-security-group"
  description = "Allow connections to Neptune instance from specific subnet"

  ingress {
    from_port   = 8182
    to_port     = 8182
    protocol    = "tcp"
    cidr_blocks = ["10.0.1.0/24"] # Replace with the CIDR block of the example subnet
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

# Neptune Cluster
resource "aws_neptune_cluster" "neptune_cluster" {
  cluster_identifier                  = "neptune-cluster"
  engine                              = "neptune"
  backup_retention_period             = 5
  preferred_backup_window             = "07:00-09:00"
  skip_final_snapshot                 = true
  iam_database_authentication_enabled = true
  apply_immediately                   = true
  neptune_subnet_group_name           = aws_neptune_subnet_group.subnet_group.name
  neptune_cluster_parameter_group_name = aws_neptune_parameter_group.cluster_param_group.name
  vpc_security_group_ids              = [aws_security_group.neptune_sg.id]
  iam_roles                           = [aws_iam_role.neptune_role.arn]

  tags = {
    Name = "Neptune Cluster"
  }
}

# Neptune Cluster Instance
resource "aws_neptune_cluster_instance" "neptune_instance" {
  cluster_identifier                 = aws_neptune_cluster.neptune_cluster.id
  instance_class                     = "db.r5.large"
  apply_immediately                  = true
  neptune_subnet_group_name          = aws_neptune_subnet_group.subnet_group.name
  neptune_parameter_group_name       = aws_neptune_parameter_group.instance_param_group.name
  publicly_accessible                = false

  tags = {
    Name = "Neptune Instance"
  }
}