provider "aws" {
  region = "us-east-1"
}

# Create a custom DB parameter group for PostgreSQL
resource "aws_db_parameter_group" "postgresql_pg" {
  name   = "custom-postgresql-pg"
  family = "postgres13"

  parameter {
    name  = "log_connections"
    value = "1"
  }

  parameter {
    name  = "log_disconnections"
    value = "1"
  }

  description = "Custom parameter group for PostgreSQL"
}

# Create a security group for the RDS instance
resource "aws_security_group" "rds_sg" {
  name        = "rds-security-group"
  description = "Allow database access"

  ingress {
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # Allow access from anywhere (not recommended for production)
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# Create the PostgreSQL RDS instance
resource "aws_db_instance" "postgresql_instance" {
  identifier              = "memory-optimized-postgres"
  instance_class          = "db.r5.large" # Memory-optimized instance type
  engine                  = "postgres"
  engine_version          = "13.7"
  allocated_storage       = 20
  max_allocated_storage   = 100
  storage_type            = "gp2"
  username                = "admin"
  password                = "securepassword123"
  db_name                 = "mydatabase"
  parameter_group_name    = aws_db_parameter_group.postgresql_pg.name
  vpc_security_group_ids  = [aws_security_group.rds_sg.id]
  publicly_accessible     = true
  multi_az                = true
  apply_immediately       = true
  backup_retention_period = 7
  skip_final_snapshot     = true
  tags = {
    Name = "MemoryOptimizedPostgres"
  }
}