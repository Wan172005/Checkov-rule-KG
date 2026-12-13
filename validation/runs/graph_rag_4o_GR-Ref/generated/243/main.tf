provider "aws" {
  region = "us-east-1"
}

# Create a custom Neptune parameter group
resource "aws_neptune_parameter_group" "custom" {
  family = "neptune1"
  name   = "custom-neptune-parameter-group"

  parameter {
    name  = "neptune_query_timeout"
    value = "30"
  }

  tags = {
    Name = "Custom Neptune Parameter Group"
  }
}

# Create a security group to allow connections from two example subnets
resource "aws_security_group" "neptune_sg" {
  name        = "neptune-security-group"
  description = "Security group for Neptune cluster"
  vpc_id      = aws_vpc.main.id

  ingress {
    from_port   = 8182
    to_port     = 8182
    protocol    = "tcp"
    cidr_blocks = ["10.0.1.0/24", "10.0.2.0/24"] # Example subnets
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

# Create a Neptune subnet group
resource "aws_neptune_subnet_group" "default" {
  name       = "neptune-subnet-group"
  subnet_ids = [aws_subnet.subnet1.id, aws_subnet.subnet2.id]

  tags = {
    Name = "Neptune Subnet Group"
  }
}

# Create an IAM role for Neptune cluster
resource "aws_iam_role" "neptune_role" {
  name               = "neptune-cluster-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole",
        Effect    = "Allow",
        Principal = {
          Service = "neptune.amazonaws.com"
        }
      }
    ]
  })

  tags = {
    Name = "Neptune IAM Role"
  }
}

# Create the Neptune cluster
resource "aws_neptune_cluster" "default" {
  cluster_identifier                  = "neptune-cluster"
  engine                              = "neptune"
  backup_retention_period             = 5
  preferred_backup_window             = "07:00-09:00"
  skip_final_snapshot                 = true
  iam_database_authentication_enabled = true
  apply_immediately                   = true
  neptune_subnet_group_name           = aws_neptune_subnet_group.default.name
  vpc_security_group_ids              = [aws_security_group.neptune_sg.id]
  neptune_cluster_parameter_group_name = aws_neptune_parameter_group.custom.name

  tags = {
    Name = "Neptune Cluster"
  }
}

# Create a Neptune cluster instance
resource "aws_neptune_cluster_instance" "default" {
  count              = 1
  cluster_identifier = aws_neptune_cluster.default.id
  instance_class     = "db.r4.large"
  apply_immediately  = true

  tags = {
    Name = "Neptune Cluster Instance"
  }
}

# Example subnets (replace with actual subnet IDs)
resource "aws_subnet" "subnet1" {
  vpc_id     = aws_vpc.main.id
  cidr_block = "10.0.1.0/24"

  tags = {
    Name = "Subnet 1"
  }
}

resource "aws_subnet" "subnet2" {
  vpc_id     = aws_vpc.main.id
  cidr_block = "10.0.2.0/24"

  tags = {
    Name = "Subnet 2"
  }
}

# Example VPC (replace with actual VPC ID)
resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"

  tags = {
    Name = "Main VPC"
  }
}