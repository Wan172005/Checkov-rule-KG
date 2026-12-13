# Provider Configuration
provider "aws" {
  region = "us-east-1"
}

# Variables for database configuration
variable "db_instance_class" {
  default = "db.t3.micro"
}

variable "db_engine" {
  default = "mysql"
}

variable "db_username" {
  default = "admin"
}

variable "db_password" {
  default = "securepassword123"
}

variable "db_allocated_storage" {
  default = 20
}

variable "db_max_allocated_storage" {
  default = 100
}

# RDS Database Instance
resource "aws_db_instance" "example" {
  identifier              = "example-db-instance"
  instance_class          = var.db_instance_class
  engine                  = var.db_engine
  username                = var.db_username
  password                = var.db_password
  allocated_storage       = var.db_allocated_storage
  max_allocated_storage   = var.db_max_allocated_storage
  publicly_accessible     = false
  skip_final_snapshot     = true

  tags = {
    Name = "example-db-instance"
  }
}