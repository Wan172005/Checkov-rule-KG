provider "aws" {
  region = "us-east-1"
}

# Primary RDS Instance
resource "aws_db_instance" "primary" {
  allocated_storage    = 20
  db_name              = "primarydb"
  engine               = "mysql"
  engine_version       = "8.0"
  instance_class       = "db.t3.micro"
  username             = "admin"
  password             = "securepassword123"
  parameter_group_name = "default.mysql8.0"
  skip_final_snapshot  = true
  publicly_accessible  = true
  storage_type         = "gp2"
  multi_az             = false
  deletion_protection  = false
}

# Replica RDS Instance
resource "aws_db_instance" "replica" {
  replicate_source_db  = aws_db_instance.primary.id
  instance_class       = "db.t3.micro"
  publicly_accessible  = true
  storage_type         = "gp2"
  multi_az             = false
  deletion_protection  = false
}