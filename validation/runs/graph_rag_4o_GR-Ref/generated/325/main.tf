terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

# Generate a random identifier prefix for the RDS instance
resource "random_id" "rds_identifier" {
  byte_length = 8
}

# Generate a random password for the RDS instance
resource "random_password" "rds_password" {
  length  = 16
  special = true
}

# Create the RDS instance
resource "aws_db_instance" "mysql_instance" {
  allocated_storage    = 20
  db_name              = "mydb"
  engine               = "mysql"
  engine_version       = "8.0"
  instance_class       = "db.t3.micro"
  username             = "admin"
  password             = random_password.rds_password.result
  identifier_prefix    = "rds-${random_id.rds_identifier.hex}"
  parameter_group_name = "default.mysql8.0"
  skip_final_snapshot  = true

  tags = {
    Name = "MySQL-RDS-Instance"
  }
}

# Output the generated password and identifier for reference
output "rds_password" {
  value       = random_password.rds_password.result
  description = "The randomly generated password for the RDS instance."
  sensitive   = true
}

output "rds_identifier" {
  value       = aws_db_instance.mysql_instance.id
  description = "The unique identifier of the RDS instance."
}