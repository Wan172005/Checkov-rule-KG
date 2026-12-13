provider "aws" {
  region = "us-west-2"
}

variable "vpc_id" {
  description = "The VPC ID where the database will be provisioned."
  default     = "vpc-12345678"
}

variable "subnet_ids" {
  description = "A list of subnet IDs for the database instances."
  default     = ["subnet-12345678", "subnet-87654321"]
}

variable "db_instance_class" {
  description = "The instance type for the PostgreSQL database."
  default     = "db.t3.micro"
}

variable "db_storage_size" {
  description = "Storage size for the RDS instance in GB."
  default     = 20
}

resource "aws_kms_key" "db_key" {
  description = "KMS Key for RDS database encryption"
}

resource "aws_security_group" "db_sg" {
  name        = "rds_security_group"
  vpc_id     = var.vpc_id

  ingress {
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/16"] # Replace with your CIDR range
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_db_parameter_group" "postgres_parameter_group" {
  name        = "custom_postgres_param_group"
  family      = "postgres14"
  description = "Custom PostgreSQL parameter group"

  parameter {
    name  = "max_connections"
    value = "100"
  }
}

resource "aws_db_instance" "postgres_db" {
  identifier              = "my-postgres-db"
  instance_class          = var.db_instance_class
  allocated_storage        = var.db_storage_size
  engine                 = "postgres"
  engine_version          = "14.6"
  multi_az                = true
  storage_encrypted       = true
  kms_key_id              = aws_kms_key.db_key.id
  db_subnet_group_name    = aws_db_subnet_group.default.name
  vpc_security_group_ids   = [aws_security_group.db_sg.id]
  db_parameter_group_name = aws_db_parameter_group.postgres_parameter_group.name
  final_snapshot_identifier = "final-snapshot-${var.db_instance_suffix}"
  skip_final_snapshot      = false

  tags = {
    Name = "PostgreSQL Database"
  }
}

resource "aws_db_subnet_group" "default" {
  name       = "my-db-subnet-group"
  subnet_ids = var.subnet_ids

  tags = {
    Name = "My DB Subnet Group"
  }
}