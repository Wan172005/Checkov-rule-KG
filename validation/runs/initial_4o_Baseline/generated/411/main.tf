provider "aws" {
  region = "us-west-2" # Replace with your desired region
}

resource "aws_db_instance" "my_mysql_instance" {
  allocated_storage    = 20
  storage_type       = "standard"
  engine             = "mysql"
  engine_version     = "8.0"
  instance_class     = "db.t3.micro"
  db_name            = "mydatabase"
  username           = "admin"
  password           = "Password123!" # Use a secure method to handle sensitive data
  skip_final_snapshot = true

  tags = {
    Name = "MyMySQLInstance"
  }
}

resource "aws_db_subnet_group" "my_mysql_subnet_group" {
  name       = "my_mysql_subnet_group"
  subnet_ids = ["subnet-12345678", "subnet-87654321"] # Replace with valid subnet IDs

  tags = {
    Name = "My MySQL Subnet Group"
  }
}

resource "aws_db_parameter_group" "my_mysql_param_group" {
  name   = "my_mysql_param_group"
  family = "mysql8.0"

  tags = {
    Name = "My MySQL Parameter Group"
  }
}