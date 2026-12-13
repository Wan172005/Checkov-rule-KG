provider "aws" {
  region = "us-west-2"
}

resource "random_pet" "rds_identifier" {
  length = 2
}

resource "random_password" "rds_password" {
  length           = 16
  special          = true
  override_special = "_%@"
}

resource "aws_db_instance" "rds_instance" {
  allocated_storage    = 20
  db_name              = "mydb"
  engine               = "mysql"
  engine_version       = "8.0"
  instance_class       = "db.t3.micro"
  username             = "admin"
  password             = random_password.rds_password.result
  identifier           = random_pet.rds_identifier.id
  parameter_group_name = "default.mysql8.0"
  skip_final_snapshot  = true
  publicly_accessible  = false
  storage_encrypted    = true
  tags = {
    Name = "RDSInstance-${random_pet.rds_identifier.id}"
  }
}