provider "aws" {
  region = "us-west-2"
}

resource "aws_db_instance" "default" {
  identifier             = "my-postgresql-instance"
  engine                = "postgres"
  instance_class        = "db.t2.micro"
  allocated_storage      = 20
  storage_type          = "gp2"
  username              = var.db_username
  password              = var.db_password
  db_name               = var.db_name
  skip_final_snapshot   = true

  tags = {
    Name = "MyPostgreSQLInstance"
  }
}

variable "db_username" {
  description = "Database username"
  type        = string
  default     = "admin"
}

variable "db_password" {
  description = "Database password"
  type        = string
  default     = "SuperSecurePassword123!"
}

variable "db_name" {
  description = "The name of the database to create"
  type        = string
  default     = "mydatabase"
}