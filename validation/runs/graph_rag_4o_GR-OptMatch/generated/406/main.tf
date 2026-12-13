provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

resource "aws_db_instance" "basic_rds" {
  allocated_storage           = 20                     # 20 GB of storage
  instance_class              = "db.t3.micro"          # Basic instance type
  engine                      = "mysql"                # MySQL database engine
  engine_version              = "8.0.28"              # MySQL version
  username                    = "admin"                # Master username
  password                    = "securepassword123"    # Master password
  db_name                     = "mydatabase"           # Database name
  multi_az                    = false                  # Single AZ deployment
  storage_encrypted           = true                   # Enable storage encryption
  backup_retention_period     = 7                      # Retain backups for 7 days
  publicly_accessible         = false                  # Restrict public access
  skip_final_snapshot         = true                   # Skip final snapshot on deletion

  tags = {
    Name        = "BasicRDSInstance"
    Environment = "Development"
  }
}