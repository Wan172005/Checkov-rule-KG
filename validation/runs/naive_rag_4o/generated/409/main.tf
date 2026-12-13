provider "aws" {
  region = "us-east-1"
}

resource "aws_db_parameter_group" "memory_optimized_pg" {
  name   = "memory-optimized-pg"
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

  parameter {
    name  = "effective_cache_size"
    value = "2GB"
  }

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_security_group" "rds_security_group" {
  name        = "rds-security-group"
  description = "Allow access to RDS instance"

  ingress {
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # Open to all for demonstration purposes; restrict in production
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_db_instance" "memory_optimized_postgres" {
  identifier              = "memory-optimized-postgres"
  engine                  = "postgres"
  engine_version          = "13.4"
  instance_class          = "db.r5.large" # Memory-optimized instance type
  allocated_storage       = 100
  max_allocated_storage   = 200
  storage_type            = "gp2"
  db_name                 = "memoryoptimizeddb"
  username                = "admin"
  password                = "securepassword123"
  parameter_group_name    = aws_db_parameter_group.memory_optimized_pg.name
  vpc_security_group_ids  = [aws_security_group.rds_security_group.id]
  apply_immediately       = true
  skip_final_snapshot     = true
  publicly_accessible     = true
  multi_az                = false
  backup_retention_period = 7
  maintenance_window      = "Mon:00:00-Mon:03:00"
}

resource "aws_iam_role" "rds_secrets_manager_role" {
  name = "rds-secrets-manager-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Effect    = "Allow"
        Principal = {
          Service = "rds.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "rds_secrets_manager_policy" {
  role       = aws_iam_role.rds_secrets_manager_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonRDSFullAccess"
}