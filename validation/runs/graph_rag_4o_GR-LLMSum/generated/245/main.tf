provider "aws" {
  region = "us-east-1"
}

# VPC and Subnet Configuration
data "aws_vpc" "default" {
  default = true
}

data "aws_subnet" "example" {
  vpc_id = data.aws_vpc.default.id
  availability_zone = "us-east-1a"
}

# Security Group to allow connections only from the example subnet
resource "aws_security_group" "neptune_sg" {
  name        = "neptune-security-group"
  description = "Allow connections only from the example subnet"
  vpc_id      = data.aws_vpc.default.id

  ingress {
    from_port   = 8182
    to_port     = 8182
    protocol    = "tcp"
    cidr_blocks = [data.aws_subnet.example.cidr_block]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# Custom Parameter Group for the Cluster
resource "aws_neptune_cluster_parameter_group" "custom_cluster_pg" {
  name        = "custom-cluster-parameter-group"
  family      = "neptune1"
  description = "Custom parameter group for Neptune cluster"

  parameter {
    name  = "neptune_query_timeout"
    value = "120000"
  }
}

# Custom Parameter Group for the Instance
resource "aws_neptune_parameter_group" "custom_instance_pg" {
  name        = "custom-instance-parameter-group"
  family      = "neptune1"
  description = "Custom parameter group for Neptune instance"

  parameter {
    name  = "neptune_query_timeout"
    value = "60000"
  }
}

# Subnet Group for Neptune
resource "aws_neptune_subnet_group" "neptune_subnet_group" {
  name       = "neptune-subnet-group"
  subnet_ids = [data.aws_subnet.example.id]

  tags = {
    Name = "neptune-subnet-group"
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
  neptune_subnet_group_name           = aws_neptune_subnet_group.neptune_subnet_group.name
  vpc_security_group_ids              = [aws_security_group.neptune_sg.id]
  neptune_cluster_parameter_group_name = aws_neptune_cluster_parameter_group.custom_cluster_pg.name

  tags = {
    Name = "neptune-cluster"
  }
}

# Neptune Cluster Instance
resource "aws_neptune_cluster_instance" "example" {
  cluster_identifier         = aws_neptune_cluster.default.id
  instance_class             = "db.r4.large"
  apply_immediately          = true
  neptune_parameter_group_name = aws_neptune_parameter_group.custom_instance_pg.name
  neptune_subnet_group_name  = aws_neptune_subnet_group.neptune_subnet_group.name
  publicly_accessible        = false
  engine                     = "neptune"

  tags = {
    Name = "neptune-instance"
  }
}