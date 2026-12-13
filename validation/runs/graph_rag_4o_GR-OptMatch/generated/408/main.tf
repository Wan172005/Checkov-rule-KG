provider "aws" {
  region = "us-east-1"
}

resource "aws_db_instance" "postgres_instance" {
  allocated_storage    = 20
  db_name              = "my_postgres_db"
  engine               = "postgres"
  engine_version       = "14.5" # Specify a stable PostgreSQL version
  instance_class       = "db.t4g.large"
  username             = "admin"
  password             = "securepassword123"
  parameter_group_name = "default.postgres14"
  skip_final_snapshot  = true
  publicly_accessible  = false
  storage_encrypted    = true
  multi_az             = false

  tags = {
    Name        = "PostgresDB"
    Environment = "Development"
  }
}