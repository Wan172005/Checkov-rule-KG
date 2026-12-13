provider "aws" {
  region = "us-east-1"
}

# Create a VPC
resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"

  tags = {
    Name = "MainVPC"
  }
}

# Create a Subnet
resource "aws_subnet" "main" {
  vpc_id     = aws_vpc.main.id
  cidr_block = "10.0.1.0/24"

  tags = {
    Name = "MainSubnet"
  }
}

# Create an IAM Role for RDS Monitoring
data "aws_iam_policy_document" "rds_monitoring_policy" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["monitoring.rds.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "rds_monitoring_role" {
  name               = "rds_monitoring_role"
  assume_role_policy = data.aws_iam_policy_document.rds_monitoring_policy.json

  tags = {
    Name = "RDSMonitoringRole"
  }
}

# Create a PostgreSQL RDS Instance
resource "aws_db_instance" "postgresql" {
  allocated_storage      = 20
  engine                 = "postgres"
  engine_version         = "13.4"
  instance_class         = "db.t3.micro"
  username               = "admin"
  password               = "securepassword123"
  db_name                = "mydatabase"
  parameter_group_name   = "default.postgres13"
  skip_final_snapshot    = true
  publicly_accessible    = false
  multi_az               = false
  backup_retention_period = 7
  vpc_security_group_ids = [] # Add security group IDs if needed
  db_subnet_group_name   = aws_subnet.main.id

  tags = {
    Name = "PostgreSQLInstance"
  }
}