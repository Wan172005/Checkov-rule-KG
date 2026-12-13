# Provider configuration
provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

# Generate a random, human-readable identifier for the RDS instance
resource "random_pet" "rds_identifier" {
  length    = 2
  separator = "-"
}

# Generate a secure, random password for the RDS instance
resource "random_password" "rds_password" {
  length           = 16
  special          = true
  override_special = "!@#$%^&*()-_=+[]{}<>?"
}

# Create the RDS instance
resource "aws_db_instance" "example" {
  identifier                  = random_pet.rds_identifier.id
  allocated_storage           = 20
  instance_class              = "db.t3.micro"
  engine                      = "mysql"
  engine_version              = "8.0"
  username                    = "admin"
  password                    = random_password.rds_password.result
  publicly_accessible         = false
  storage_encrypted           = true
  backup_retention_period     = 7
  skip_final_snapshot         = true
  apply_immediately           = true

  # Optional: Add tags for better resource management
  tags = {
    Name = "example-rds-instance"
    Environment = "development"
  }
}

# Output the generated identifier and password
output "rds_identifier" {
  value = random_pet.rds_identifier.id
}

output "rds_password" {
  value       = random_password.rds_password.result
  sensitive   = true
}