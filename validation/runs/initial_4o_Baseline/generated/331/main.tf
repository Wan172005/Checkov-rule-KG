provider "aws" {
  region = "us-east-1"
}

locals {
  db_instance_identifier = "my-postgres-db"
  db_parameter_group_name = "my-postgres-parameter-group"
  db_subnet_group_name = "my-postgres-subnet-group"
  db_identifier = "my-postgres-db-instance"
  kms_key_alias = "my-kms-key"
  vpc_cidr_block = "10.0.0.0/16"
  subnet_cidr_block_a = "10.0.1.0/24"
  subnet_cidr_block_b = "10.0.2.0/24"
}

resource "aws_vpc" "my_vpc" {
  cidr_block = local.vpc_cidr_block
}

resource "aws_subnet" "subnet_a" {
  vpc_id     = aws_vpc.my_vpc.id
  cidr_block = local.subnet_cidr_block_a
}

resource "aws_subnet" "subnet_b" {
  vpc_id     = aws_vpc.my_vpc.id
  cidr_block = local.subnet_cidr_block_b
}

resource "aws_kms_key" "my_kms_key" {
  description = "KMS key for RDS encryption"
}

resource "aws_default_kms_key" "default_kms_key" {
  alias = local.kms_key_alias
}

resource "aws_db_parameter_group" "my_parameter_group" {
  name   = local.db_parameter_group_name
  family = "postgres15"

  parameter {
    name  = "max_connections"
    value = "100"
  }
}

resource "aws_db_subnet_group" "my_subnet_group" {
  name       = local.db_subnet_group_name
  subnet_ids = [aws_subnet.subnet_a.id, aws_subnet.subnet_b.id]
}

resource "aws_security_group" "db_security_group" {
  vpc_id = aws_vpc.my_vpc.id

  ingress {
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # Adjust for actual security requirements
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1" # All traffic
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_db_instance" "my_postgres_instance" {
  identifier              = local.db_identifier
  allocated_storage        = 50
  storage_type            = "gp2"
  engine                 = "postgres"
  engine_version         = "15"
  instance_class         = "db.t3.micro"
  multi_az               = true
  username               = "admin"
  password               = "ChangeMe123!"  # Update with a more secure method
  db_subnet_group_name   = aws_db_subnet_group.my_subnet_group.name
  vpc_security_group_ids = [aws_security_group.db_security_group.id]
  skip_final_snapshot    = true
  kms_key_id             = aws_kms_key.my_kms_key.id
  parameter_group_name    = aws_db_parameter_group.my_parameter_group.name
}