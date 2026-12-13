# Provider Configuration
provider "aws" {
  region = "us-west-2" # Specify the desired AWS region
}

# Public Subnets (Example Subnet IDs)
variable "public_subnet_ids" {
  default = ["subnet-0abcd1234efgh5678", "subnet-0ijkl1234mnop5678"] # Replace with actual subnet IDs
}

# Security Group for RDS Instance
resource "aws_security_group" "rds_sg" {
  name        = "rds-postgresql-sg"
  description = "Security group for PostgreSQL RDS instance"
  vpc_id      = "vpc-0abcd1234efgh5678" # Replace with your VPC ID

  ingress {
    description = "Allow PostgreSQL traffic"
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # Open to all for testing purposes; restrict in production
  }

  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# IAM Role for RDS Monitoring
resource "aws_iam_role" "rds_monitoring" {
  name               = "rds-monitoring-role"
  assume_role_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Action": "sts:AssumeRole",
      "Effect": "Allow",
      "Principal": {
        "Service": "monitoring.rds.amazonaws.com"
      }
    }
  ]
}
EOF
}

resource "aws_iam_role_policy_attachment" "rds_monitoring_policy" {
  role       = aws_iam_role.rds_monitoring.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonRDSEnhancedMonitoringRole"
}

# RDS Instance Configuration
resource "aws_db_instance" "postgresql" {
  identifier              = "airbyte-postgresql-test"
  instance_class          = "db.t3.medium" # Choose an appropriate instance type
  allocated_storage       = 500
  engine                  = "postgres"
  engine_version          = "15.2" # Specify PostgreSQL 15 version
  username                = "airbyte_user"
  password                = "securepassword123" # Replace with a secure password
  db_name                 = "airbyte_test_db"
  publicly_accessible     = true
  vpc_security_group_ids  = [aws_security_group.rds_sg.id]
  db_subnet_group_name    = aws_db_subnet_group.public_subnets.name
  backup_retention_period = 7
  auto_minor_version_upgrade = true
  monitoring_interval     = 60
  monitoring_role_arn     = aws_iam_role.rds_monitoring.arn
  apply_immediately       = true
  storage_type            = "gp2"
  multi_az                = false
  tags = {
    Name = "Airbyte PostgreSQL Test"
    Environment = "Test"
  }
}

# Subnet Group for RDS Instance
resource "aws_db_subnet_group" "public_subnets" {
  name       = "public-subnet-group"
  subnet_ids = var.public_subnet_ids
  description = "Subnet group for public RDS instance"
}