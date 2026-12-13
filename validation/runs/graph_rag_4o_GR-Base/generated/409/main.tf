provider "aws" {
  region = "us-east-1"
}

resource "aws_db_parameter_group" "postgresql_memory_optimized" {
  name   = "postgresql-memory-optimized"
  family = "postgres13"

  parameter {
    name  = "work_mem"
    value = "64MB"
  }

  parameter {
    name  = "maintenance_work_mem"
    value = "128MB"
  }

  parameter {
    name  = "shared_buffers"
    value = "512MB"
  }
}

resource "aws_db_instance" "postgresql_instance" {
  allocated_storage    = 20
  db_name              = "memory_optimized_db"
  engine               = "postgres"
  engine_version       = "13.4"
  instance_class       = "db.r5.large"
  username             = "admin"
  password             = "securepassword123"
  parameter_group_name = aws_db_parameter_group.postgresql_memory_optimized.name
  publicly_accessible  = true
  skip_final_snapshot  = true
}