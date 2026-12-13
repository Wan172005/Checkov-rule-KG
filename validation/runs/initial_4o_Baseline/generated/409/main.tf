provider "aws" {
  region = "us-west-2"
}

resource "aws_db_subnet_group" "example" {
  name       = "example-subnet-group"
  subnet_ids = ["subnet-abcde012", "subnet-abcde013"]

  tags = {
    Name = "example-subnet-group"
  }
}

resource "aws_db_instance" "example" {
  identifier          = "example-postgres"
  allocated_storage    = 100
  engine              = "postgres"
  engine_version      = "13.3"
  instance_class      = "db.r5.large"  # Memory optimized instance type
  username            = "masteruser"
  password            = "MasterPassword123!"
  db_name             = "exampledb"
  multi_az            = false
  publicly_accessible  = false
  db_subnet_group_name = aws_db_subnet_group.example.name
  skip_final_snapshot  = true

  tags = {
    Name = "example-postgres-db"
  }
}

resource "aws_db_parameter_group" "example" {
  name        = "example-postgres-parameter-group"
  family      = "postgres13"
  description = "PostgreSQL Parameter Group for Memory Optimization"

  parameter {
    name  = "work_mem"
    value = "64MB"
  }

  parameter {
    name  = "shared_buffers"
    value = "1GB"
  }

  parameter {
    name  = "maintenance_work_mem"
    value = "256MB"
  }
}

resource "aws_security_group" "example" {
  name        = "example-postgres-sg"
  description = "Security group for PostgreSQL DB"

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

resource "aws_db_instance" "example" {
  identifier          = "example-postgres"
  allocated_storage    = 100
  engine              = "postgres"
  engine_version      = "13.3"
  instance_class      = "db.r5.large"
  username            = "masteruser"
  password            = "MasterPassword123!"
  db_name             = "exampledb"
  multi_az            = false
  publicly_accessible  = false
  db_subnet_group_name = aws_db_subnet_group.example.name
  db_parameter_group_name = aws_db_parameter_group.example.name
  vpc_security_group_ids = [aws_security_group.example.id]
  skip_final_snapshot  = true

  tags = {
    Name = "example-postgres-db"
  }
}