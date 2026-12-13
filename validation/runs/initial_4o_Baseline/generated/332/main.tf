provider "aws" {
  region = "us-west-2"
}

variable "vpc_id" {
  description = "The VPC ID where the RDS instance will be provisioned"
  default     = "vpc-xxxxxxxx"
}

variable "subnet_ids" {
  description = "List of Subnet IDs for the RDS instance"
  type        = list(string)
  default     = ["subnet-xxxxxxxx", "subnet-xxxxxxxx"]
}

variable "db_username" {
  description = "Username for the database"
  default     = "dbadmin"
}

variable "db_password" {
  description = "Password for the database"
  default     = "SecurePassw0rd!"
}

resource "aws_kms_key" "rds_encryption_key" {
  description = "KMS key for RDS encryption"
}

resource "aws_db_parameter_group" "postgres_parameter_group" {
  name        = "custom-postgres-params"
  family      = "postgres12"
  description = "Custom parameter group for PostgreSQL"

  parameter {
    name  = "max_connections"
    value = "100"
  }
}

resource "aws_security_group" "rds_security_group" {
  name        = "rds_security_group"
  description = "Security group for RDS instance"
  vpc_id      = var.vpc_id

  ingress {
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_db_instance" "postgres_instance" {
  identifier              = "my-postgres-db"
  engine                 = "postgres"
  engine_version         = "12"
  instance_class         = "db.t3.micro"
  allocated_storage       = 20
  storage_encrypted      = true
  kms_key_id             = aws_kms_key.rds_encryption_key.id
  db_subnet_group_name    = aws_db_subnet_group.postgres_subnet_group.name
  vpc_security_group_ids  = [aws_security_group.rds_security_group.id]
  multi_az               = true
  backup_retention_period = 7
  username               = var.db_username
  password               = var.db_password
  parameter_group_name   = aws_db_parameter_group.postgres_parameter_group.name
  skip_final_snapshot    = true
}

resource "aws_db_subnet_group" "postgres_subnet_group" {
  name       = "my-postgres-subnet-group"
  subnet_ids = var.subnet_ids
}

output "db_instance_endpoint" {
  value = aws_db_instance.postgres_instance.endpoint
}