# Provider Configuration
provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

# Random Password Generation
resource "random_password" "db_password" {
  length           = 16
  special          = true
  override_special = "_%@"
}

# Security Group for Public Access
resource "aws_security_group" "public_access" {
  name        = "public-access-sg"
  description = "Allow public access to MySQL database"

  ingress {
    description = "Allow MySQL access"
    from_port   = 3306
    to_port     = 3306
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # Public access
  }

  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# RDS Instance Configuration
resource "aws_db_instance" "mysql_instance" {
  allocated_storage    = 200
  db_name              = "mydb"
  engine               = "mysql"
  engine_version       = "5.7"
  instance_class       = "db.t3.micro"
  username             = "admin"
  password             = random_password.db_password.result
  publicly_accessible  = true
  vpc_security_group_ids = [aws_security_group.public_access.id]
  skip_final_snapshot  = true
  parameter_group_name = "default.mysql5.7"
}