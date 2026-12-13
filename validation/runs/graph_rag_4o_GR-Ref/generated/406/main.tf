provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

resource "aws_db_instance" "basic_rds" {
  allocated_storage    = 20                     # Minimum storage size in GB
  instance_class       = "db.t3.micro"          # Basic instance type
  engine               = "mysql"                # Database engine
  engine_version       = "8.0.28"               # MySQL version
  username             = "admin"                # Master username
  password             = "securepassword123"    # Master password
  db_name              = "mydatabase"           # Name of the database
  multi_az             = false                  # Single AZ deployment
  storage_encrypted    = true                   # Enable storage encryption
  backup_retention_period = 7                   # Retain backups for 7 days
  publicly_accessible  = false                  # Restrict public access

  # Subnet group for the database
  db_subnet_group_name = aws_db_subnet_group.default.name

  tags = {
    Name        = "BasicRDSInstance"
    Environment = "Development"
  }
}

resource "aws_db_subnet_group" "default" {
  name       = "default-db-subnet-group"
  subnet_ids = ["subnet-12345678", "subnet-87654321"] # Replace with actual subnet IDs

  tags = {
    Name = "DefaultDBSubnetGroup"
  }
}