provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

resource "aws_db_instance" "basic_rds" {
  instance_class           = "db.t3.micro" # Basic instance type
  engine                   = "mysql"       # Database engine
  allocated_storage        = 20            # Storage size in GB
  username                 = "admin"       # Master username
  password                 = "password123" # Master password (must meet engine requirements)
  db_name                  = "mydatabase"  # Name of the database
  storage_encrypted        = true          # Enable storage encryption
  backup_retention_period  = 7             # Retain backups for 7 days
  apply_immediately        = true          # Apply changes immediately
  publicly_accessible      = false         # Restrict public access
  skip_final_snapshot      = true          # Skip final snapshot on deletion

  tags = {
    Name        = "BasicRDSInstance"
    Environment = "Development"
  }
}