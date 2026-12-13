provider "aws" {
  region = "us-east-1"
}

resource "aws_db_instance" "basic_rds" {
  allocated_storage           = 100                     # Storage size in GiB
  storage_type                = "io1"                   # Provisioned IOPS storage type
  iops                        = 1000                    # Provisioned IOPS (must be a multiple between 0.5 and 50 of allocated storage)
  instance_class              = "db.m5.large"           # Instance type
  engine                      = "mysql"                 # Database engine
  engine_version              = "8.0.28"                # Engine version
  username                    = "admin"                 # Master username
  password                    = "securepassword123"     # Master password
  db_name                     = "exampledb"             # Database name
  backup_retention_period     = 7                       # Retain backups for 7 days
  apply_immediately           = true                    # Apply changes immediately
  storage_encrypted           = true                    # Enable storage encryption
  publicly_accessible         = false                   # Restrict public access
  skip_final_snapshot         = true                    # Skip final snapshot on deletion

  tags = {
    Name        = "BasicRDSInstance"
    Environment = "Development"
  }
}