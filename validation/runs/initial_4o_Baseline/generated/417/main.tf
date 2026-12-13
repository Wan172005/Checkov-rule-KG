provider "aws" {
  region = "us-west-2"
}

resource "aws_db_instance" "example" {
  allocated_storage    = 20
  engine             = "mysql"
  engine_version     = "8.0"
  instance_class     = "db.t3.micro"
  identifier         = "example-database"
  username           = "admin"
  password           = "YourSecurePassword123!"
  db_name            = "exampledb"
  skip_final_snapshot = true

  # Enable storage autoscaling
  max_allocated_storage = 100
  
  tags = {
    Name = "ExampleDB"
  }
}

resource "aws_db_parameter_group" "example" {
  name        = "example-db-parameter-group"
  family      = "mysql8.0"
  description = "MySQL parameter group for the example database"

  parameter {
    name  = "max_allowed_packet"
    value = "16777216"
  }
}