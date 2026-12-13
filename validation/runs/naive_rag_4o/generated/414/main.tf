provider "aws" {
  region = "us-east-1"
}

resource "aws_db_instance" "example" {
  identifier          = "example-rds-instance"
  instance_class      = "db.t3.micro"
  allocated_storage   = 20
  max_allocated_storage = 100
  storage_type        = "gp3"
  storage_throughput  = 125
  engine              = "mysql"
  engine_version      = "8.0.28"
  username            = "admin"
  password            = "securepassword123"
  db_name             = "exampledb"
  publicly_accessible = true
  skip_final_snapshot = true

  tags = {
    Name        = "example-rds-instance"
    Environment = "development"
  }
}