provider "aws" {
  region = "us-east-1"
}

resource "aws_db_parameter_group" "memory_optimized_pg" {
  name_prefix = "memory-optimized-pg"
  family      = "postgres13"
  description = "Memory optimized parameter group for PostgreSQL"

  parameter {
    name  = "work_mem"
    value = "64MB"
  }

  parameter {
    name  = "shared_buffers"
    value = "512MB"
  }

  parameter {
    name  = "effective_cache_size"
    value = "2GB"
  }

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_db_instance" "memory_optimized_pg" {
  identifier              = "memory-optimized-pg-instance"
  instance_class          = "db.r5.large" # Memory-optimized instance type
  engine                  = "postgres"
  engine_version          = "13.4"
  allocated_storage       = 100
  max_allocated_storage   = 200
  storage_type            = "gp2"
  multi_az                = true
  publicly_accessible     = false
  apply_immediately       = true
  parameter_group_name    = aws_db_parameter_group.memory_optimized_pg.name
  username                = "admin"
  password                = "securepassword123"
  db_name                 = "memoryoptimizeddb"
  backup_retention_period = 7
  tags = {
    Name        = "MemoryOptimizedPostgres"
    Environment = "Production"
  }
}