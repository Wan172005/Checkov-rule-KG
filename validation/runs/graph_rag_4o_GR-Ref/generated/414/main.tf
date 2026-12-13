# Provider Configuration
provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

# IAM Role for RDS (if needed for advanced features like database authentication)
data "aws_iam_policy_document" "rds_assume_role_policy" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["rds.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "rds_role" {
  name               = "rds_instance_role"
  assume_role_policy = data.aws_iam_policy_document.rds_assume_role_policy.json
}

# RDS Instance Configuration
resource "aws_db_instance" "basic_rds" {
  allocated_storage           = 20                # Minimum storage size in GiB
  storage_type                = "gp3"             # Use gp3 storage type
  storage_throughput          = 125               # Specify storage throughput (optional)
  instance_class              = "db.t3.micro"     # Basic instance type
  engine                      = "mysql"           # Database engine
  engine_version              = "8.0.28"          # MySQL version
  username                    = "admin"           # Master username
  password                    = "securepassword"  # Master password
  db_name                     = "exampledb"       # Database name
  multi_az                    = false             # Single AZ deployment
  publicly_accessible         = true              # Allow public access
  storage_encrypted           = true              # Enable storage encryption
  backup_retention_period     = 7                 # Retain backups for 7 days
  apply_immediately           = true              # Apply changes immediately

  vpc_security_group_ids = [] # Add security group IDs if needed

  tags = {
    Name        = "BasicRDSInstance"
    Environment = "Development"
  }
}