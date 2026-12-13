# Provider Configuration
provider "aws" {
  region = "us-west-2"
}

# Create an IAM Role for RDS Monitoring
resource "aws_iam_role" "rds_monitoring_role" {
  name               = "rds-monitoring-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Effect    = "Allow"
        Principal = {
          Service = "monitoring.rds.amazonaws.com"
        }
      }
    ]
  })
}

# Attach the AmazonRDSMonitoringRole policy to the IAM Role
resource "aws_iam_role_policy_attachment" "rds_monitoring_policy" {
  role       = aws_iam_role.rds_monitoring_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonRDSMonitoringRole"
}

# Create Aurora PostgreSQL Cluster
resource "aws_rds_cluster" "aurora_postgresql" {
  cluster_identifier      = "aurora-postgresql-cluster"
  engine                  = "aurora-postgresql"
  engine_version          = "13.6" # Example version, adjust as needed
  availability_zones      = ["us-west-2a", "us-west-2b", "us-west-2c"]
  database_name           = "mydb"
  master_username         = "admin"
  master_password         = "securepassword123" # Ensure this meets AWS password requirements
  backup_retention_period = 7
  preferred_backup_window = "07:00-09:00"
  apply_immediately       = true
  storage_encrypted       = true
  deletion_protection     = false
  monitoring_interval     = 60
  monitoring_role_arn     = aws_iam_role.rds_monitoring_role.arn
  vpc_security_group_ids  = [] # Add security group IDs as needed
  db_subnet_group_name    = aws_db_subnet_group.rds_subnet_group.name
}

# Create a DB Subnet Group for the Aurora Cluster
resource "aws_db_subnet_group" "rds_subnet_group" {
  name       = "aurora-postgresql-subnet-group"
  subnet_ids = ["subnet-12345678", "subnet-87654321"] # Replace with actual subnet IDs
  tags = {
    Name = "Aurora PostgreSQL Subnet Group"
  }
}

# Output the Cluster Endpoint
output "aurora_postgresql_endpoint" {
  value = aws_rds_cluster.aurora_postgresql.endpoint
}

# Output the Cluster Reader Endpoint
output "aurora_postgresql_reader_endpoint" {
  value = aws_rds_cluster.aurora_postgresql.reader_endpoint
}