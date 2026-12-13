provider "aws" {
  region = "us-east-1"
}

resource "aws_db_instance" "basic_rds" {
  allocated_storage           = 20
  storage_type                = "gp3"
  instance_class              = "db.t3.micro"
  engine                      = "mysql"
  engine_version              = "8.0.28"
  username                    = "admin"
  password                    = "securepassword123"
  db_name                     = "exampledb"
  backup_retention_period     = 7
  multi_az                    = false
  storage_encrypted           = true
  publicly_accessible         = false
  apply_immediately           = true

  tags = {
    Name        = "BasicRDSInstance"
    Environment = "Development"
  }
}