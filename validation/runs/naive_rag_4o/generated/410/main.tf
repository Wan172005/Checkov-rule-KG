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

resource "aws_db_instance" "mysql_instance" {
  identifier              = "my-mysql-instance"
  engine                  = "mysql"
  engine_version          = "8.0.28" # Specify a valid MySQL version
  instance_class          = "db.t3.micro" # Choose an appropriate instance class
  allocated_storage       = 20 # Initial storage in GiB
  max_allocated_storage   = 100 # Enable storage autoscaling up to 100 GiB
  username                = "admin"
  password                = "securepassword123" # Replace with a secure password
  apply_immediately       = true
  backup_retention_period = 7 # Retain backups for 7 days
  maintenance_window      = "Mon:00:00-Mon:03:00" # Maintenance window
  publicly_accessible     = false # Restrict public access
  skip_final_snapshot     = true # Skip final snapshot on deletion
  auto_minor_version_upgrade = true # Automatically apply minor engine upgrades
  monitoring_interval     = 60 # Enable enhanced monitoring with 60-second intervals
  tags = {
    Name = "MySQLInstance"
    Environment = "Production"
  }
}

output "db_instance_endpoint" {
  value = aws_db_instance.mysql_instance.endpoint
}

output "db_instance_arn" {
  value = aws_db_instance.mysql_instance.arn
}