provider "aws" {
  region = "us-east-1"
}

resource "aws_db_instance" "mysql_instance" {
  allocated_storage      = 20
  engine                 = "mysql"
  engine_version         = "8.0.28"
  instance_class         = "db.t2.micro"
  db_name                = "mydatabase"
  username               = "admin"
  password               = "securepassword123"
  skip_final_snapshot    = true
  storage_encrypted      = true
  backup_retention_period = 7
  parameter_group_name   = "default.mysql8.0"
  identifier             = "mysql-instance-1"
}

resource "aws_db_snapshot" "mysql_snapshot" {
  db_instance_identifier = aws_db_instance.mysql_instance.identifier
  db_snapshot_identifier = "mysql-instance-snapshot-1"
}