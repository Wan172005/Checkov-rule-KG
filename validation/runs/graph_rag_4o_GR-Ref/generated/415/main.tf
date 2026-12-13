provider "aws" {
  region = "us-east-1"
}

resource "aws_db_instance" "basic_rds" {
  allocated_storage           = 20                     # Minimum storage size in GiB
  storage_type                = "io1"                  # io1 storage type
  iops                        = 1000                   # Provisioned IOPS (must be valid for io1 storage type)
  instance_class              = "db.t3.micro"          # Basic instance class
  engine                      = "mysql"                # Database engine
  engine_version              = "8.0.28"               # MySQL version
  username                    = "admin"                # Master username
  password                    = "securepassword123"    # Master password
  db_name                     = "exampledb"            # Database name
  backup_retention_period     = 7                      # Retain backups for 7 days
  apply_immediately           = true                   # Apply changes immediately
  storage_encrypted           = true                   # Enable storage encryption
  publicly_accessible         = false                  # Restrict public access
  multi_az                    = false                  # Single AZ deployment
  deletion_protection         = false                  # Allow deletion of the instance

  tags = {
    Name        = "BasicRDSInstance"
    Environment = "Development"
  }
}