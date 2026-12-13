provider "aws" {
  region = "us-east-1"
}

# Create a custom DB parameter group for PostgreSQL
resource "aws_db_parameter_group" "postgres_memory_optimized" {
  name   = "postgres-memory-optimized"
  family = "postgres13"
  description = "Custom parameter group for memory-optimized PostgreSQL"

  parameter {
    name  = "work_mem"
    value = "65536" # Increase memory for query operations
  }

  parameter {
    name  = "shared_buffers"
    value = "512MB" # Allocate more memory for shared buffers
  }

  parameter {
    name  = "effective_cache_size"
    value = "2GB" # Optimize cache size for memory usage
  }

  tags = {
    Environment = "Production"
    Purpose     = "MemoryOptimizedPostgres"
  }
}

# Create the PostgreSQL RDS instance
resource "aws_db_instance" "postgres_memory_optimized" {
  identifier              = "memory-optimized-postgres"
  instance_class          = "db.r5.large" # Memory-optimized instance type
  engine                  = "postgres"
  engine_version          = "13.7" # Specify the PostgreSQL version
  allocated_storage       = 100 # Initial storage in GiB
  max_allocated_storage   = 200 # Enable storage autoscaling
  storage_type            = "gp2" # General Purpose SSD
  multi_az                = true # Enable Multi-AZ for high availability
  publicly_accessible     = false # Disable public access for security
  username                = "admin" # Master username
  password                = "securepassword123" # Master password
  db_name                 = "memory_optimized_db" # Database name
  parameter_group_name    = aws_db_parameter_group.postgres_memory_optimized.name
  apply_immediately       = true # Apply changes immediately
  backup_retention_period = 7 # Retain backups for 7 days
  skip_final_snapshot     = true # Skip final snapshot on deletion

  tags = {
    Environment = "Production"
    Purpose     = "MemoryOptimizedPostgres"
  }
}