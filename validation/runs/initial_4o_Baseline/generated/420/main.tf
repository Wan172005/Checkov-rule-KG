provider "aws" {
  region = "us-west-2"
}

resource "aws_db_instance" "mysql_instance" {
  identifier         = "my-mysql-instance"
  engine             = "mysql"
  engine_version     = "8.0"
  instance_class     = "db.t3.micro"
  allocated_storage   = 20
  username           = "admin"
  password           = "P@ssw0rd1234"
  db_name            = "mydatabase"
  publicly_accessible = false

  tags = {
    Name = "MySQL Instance"
  }
}

resource "aws_db_snapshot" "mysql_snapshot" {
  db_instance_identifier = aws_db_instance.mysql_instance.id
  db_snapshot_identifier = "my-mysql-snapshot"
}