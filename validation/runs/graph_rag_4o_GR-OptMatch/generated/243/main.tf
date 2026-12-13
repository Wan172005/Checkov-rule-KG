provider "aws" {
  region = "us-east-1"
}

# Create a custom Neptune parameter group
resource "aws_neptune_parameter_group" "custom" {
  name        = "custom-neptune-parameter-group"
  family      = "neptune1"
  description = "Custom parameter group for Neptune cluster"

  parameter {
    name  = "neptune_enable_audit_log"
    value = "1"
  }
}

# Create a Neptune subnet group
resource "aws_neptune_subnet_group" "example" {
  name       = "neptune-subnet-group"
  subnet_ids = ["subnet-0123456789abcdef0", "subnet-0fedcba9876543210"]

  tags = {
    Name = "NeptuneSubnetGroup"
  }
}

# Create a security group to allow access from specific subnets
resource "aws_security_group" "neptune_sg" {
  name        = "neptune-security-group"
  description = "Allow access to Neptune cluster from specific subnets"
  vpc_id      = "vpc-0123456789abcdef0"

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
    Name = "NeptuneSecurityGroup"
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
  neptune_cluster_parameter_group_name = aws_neptune_parameter_group.custom.name
  neptune_subnet_group_name           = aws_neptune_subnet_group.example.name
  vpc_security_group_ids              = [aws_security_group.neptune_sg.id]

  tags = {
    Name = "NeptuneCluster"
  }
}

# Create a Neptune cluster instance
resource "aws_neptune_cluster_instance" "example" {
  count              = 1
  cluster_identifier = aws_neptune_cluster.example.id
  engine             = "neptune"
  instance_class     = "db.r4.large"
  apply_immediately  = true

  tags = {
    Name = "NeptuneClusterInstance"
  }
}