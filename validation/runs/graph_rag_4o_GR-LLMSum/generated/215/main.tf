provider "aws" {
  region = "us-west-2"
}

# Create a subnet group for the Aurora cluster
resource "aws_db_subnet_group" "aurora_subnet_group" {
  name       = "aurora-subnet-group"
  subnet_ids = ["subnet-12345678", "subnet-87654321"] # Replace with your subnet IDs

  tags = {
    Name = "aurora-subnet-group"
  }
}

# Create the Aurora MySQL cluster
resource "aws_rds_cluster" "aurora_cluster" {
  cluster_identifier      = "aurora-mysql-cluster"
  engine                  = "aurora-mysql"
  engine_version          = "5.7.mysql_aurora.2.10.2" # Replace with the desired version
  master_username         = "admin"
  master_password         = "securepassword123" # Replace with a secure password
  backup_retention_period = 7
  preferred_backup_window = "07:00-09:00"
  availability_zones      = ["us-west-2a", "us-west-2b", "us-west-2c"]
  storage_encrypted       = true
  db_subnet_group_name    = aws_db_subnet_group.aurora_subnet_group.name

  tags = {
    Name = "aurora-mysql-cluster"
  }
}

# Create a database instance for the Aurora cluster
resource "aws_rds_cluster_instance" "aurora_instance" {
  identifier              = "aurora-mysql-instance-1"
  cluster_identifier      = aws_rds_cluster.aurora_cluster.id
  instance_class          = "db.t3.medium"
  engine                  = "aurora-mysql"
  publicly_accessible     = false
  apply_immediately       = true
  db_subnet_group_name    = aws_db_subnet_group.aurora_subnet_group.name

  tags = {
    Name = "aurora-mysql-instance-1"
  }
}