provider "aws" {
  region = "us-east-1"
}

resource "aws_db_instance" "basic_rds" {
  allocated_storage           = 100                     # Storage size in GiB
  storage_type                = "io1"                   # io1 storage type
  iops                        = 1000                    # Provisioned IOPS (10x allocated storage)
  instance_class              = "db.m5.large"           # Instance type
  engine                      = "mysql"                 # Database engine
  engine_version              = "8.0.28"                # MySQL version
  username                    = "admin"                 # Master username
  password                    = "securepassword123"     # Master password
  db_name                     = "exampledb"             # Database name
  backup_retention_period     = 7                       # Retain backups for 7 days
  storage_encrypted           = true                    # Enable storage encryption
  publicly_accessible         = false                   # Restrict public access
  apply_immediately           = true                    # Apply changes immediately
  deletion_protection         = true                    # Prevent accidental deletion

  vpc_security_group_ids      = []                      # Add security group IDs if needed
  db_subnet_group_name        = "default-subnet-group"  # Replace with your DB subnet group name

  tags = {
    Name        = "BasicRDSInstance"
    Environment = "Development"
  }
}