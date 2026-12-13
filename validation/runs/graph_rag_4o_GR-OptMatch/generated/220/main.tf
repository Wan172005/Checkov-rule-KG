provider "aws" {
  region = "us-east-1"
}

resource "aws_db_instance" "postgresql_instance" {
  allocated_storage    = 20
  db_name              = "my_postgres_db"
  engine               = "postgres"
  engine_version       = "13.4"
  instance_class       = "db.t3.micro"
  username             = "admin"
  password             = "securepassword123"
  parameter_group_name = "default.postgres13"
  skip_final_snapshot  = true
  publicly_accessible  = false
  storage_encrypted    = true

  tags = {
    Name = "PostgresQLInstance"
    Environment = "Production"
  }
}