provider "aws" {
  region = "us-east-1"
}

# Create a security group to allow inbound traffic on port 5432
resource "aws_security_group" "rds_security_group" {
  name        = "rds-postgresql-sg"
  description = "Allow inbound traffic for PostgreSQL"

  ingress {
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # Open to all for testing purposes
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "rds-postgresql-sg"
  }
}

# Create a PostgreSQL RDS instance
resource "aws_db_instance" "postgresql" {
  identifier              = "airbyte-postgresql-instance"
  instance_class          = "db.t3.micro"
  allocated_storage       = 5
  max_allocated_storage   = 20 # Enable storage autoscaling
  engine                  = "postgres"
  engine_version          = "15"
  username                = "admin"
  password                = "securepassword123" # Replace with a secure password
  publicly_accessible     = true
  vpc_security_group_ids  = [aws_security_group.rds_security_group.id]
  apply_immediately       = true
  auto_minor_version_upgrade = true
  backup_retention_period = 7 # Retain backups for 7 days
  skip_final_snapshot     = true

  tags = {
    Name = "airbyte-postgresql-instance"
  }
}

# Output the RDS endpoint
output "rds_endpoint" {
  value = aws_db_instance.postgresql.endpoint
  description = "The endpoint of the PostgreSQL RDS instance"
}