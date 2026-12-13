provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

resource "aws_db_instance" "postgresql_instance" {
  identifier              = "my-postgresql-db"
  engine                  = "postgres"
  engine_version          = "13.4" # Specify the PostgreSQL version
  instance_class          = "db.t3.micro" # Instance type
  allocated_storage       = 20 # Initial storage in GiB
  max_allocated_storage   = 100 # Enable storage autoscaling up to 100 GiB
  storage_type            = "gp2" # General Purpose SSD
  publicly_accessible     = false # Restrict public access
  multi_az                = false # Single AZ deployment
  username                = "admin" # Master username
  password                = "securepassword123" # Master password
  db_name                 = "mydatabase" # Database name
  backup_retention_period = 7 # Retain backups for 7 days
  skip_final_snapshot     = true # Skip final snapshot on deletion

  maintenance_window = "Mon:00:00-Mon:03:00" # Maintenance window
  monitoring_interval = 60 # Enable enhanced monitoring with 60-second intervals

  tags = {
    Name        = "PostgreSQLInstance"
    Environment = "Production"
  }
}

resource "aws_security_group" "db_security_group" {
  name        = "db-security-group"
  description = "Allow access to the PostgreSQL database"

  ingress {
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/16"] # Replace with your VPC CIDR block
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "DBSecurityGroup"
  }
}

resource "aws_db_subnet_group" "db_subnet_group" {
  name       = "db-subnet-group"
  description = "Subnet group for RDS instance"
  subnet_ids = ["subnet-12345678", "subnet-87654321"] # Replace with your subnet IDs

  tags = {
    Name = "DBSubnetGroup"
  }
}