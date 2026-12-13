provider "aws" {
  region = "us-east-1"
}

# Random password generation for the database
resource "random_password" "db_password" {
  length           = 16
  special          = true
  override_special = "_%@"
}

# Security group to allow public access to the database
resource "aws_security_group" "public_access" {
  name        = "public-access-sg"
  description = "Allow public access to RDS instance"

  ingress {
    from_port   = 3306
    to_port     = 3306
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # Public access
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "PublicAccessSG"
  }
}

# MySQL RDS instance
resource "aws_db_instance" "mysql_instance" {
  allocated_storage    = 20
  db_name              = "mydatabase"
  engine               = "mysql"
  engine_version       = "8.0"
  instance_class       = "db.t3.micro"
  username             = "admin"
  password             = random_password.db_password.result
  vpc_security_group_ids = [aws_security_group.public_access.id]
  publicly_accessible  = true
  skip_final_snapshot  = false
  parameter_group_name = "default.mysql8.0"

  tags = {
    Name = "MySQLInstance"
  }
}