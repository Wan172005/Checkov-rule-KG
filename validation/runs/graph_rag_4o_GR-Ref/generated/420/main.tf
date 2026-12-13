# Provider Configuration
provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

# RDS MySQL Instance
resource "aws_db_instance" "mysql_instance" {
  allocated_storage    = 20
  db_name              = "mydb"
  engine               = "mysql"
  engine_version       = "8.0"
  instance_class       = "db.t3.micro"
  username             = "admin"
  password             = "securepassword123"
  parameter_group_name = "default.mysql8.0"
  skip_final_snapshot  = true

  # Optional configurations
  backup_retention_period = 7
  publicly_accessible     = false
  storage_encrypted       = true
  tags = {
    Name = "MySQLInstance"
  }
}

# Snapshot of the RDS Instance
resource "aws_db_snapshot" "mysql_snapshot" {
  db_instance_identifier = aws_db_instance.mysql_instance.identifier
  db_snapshot_identifier = "mysql-instance-snapshot"

  tags = {
    Name = "MySQLSnapshot"
  }
}