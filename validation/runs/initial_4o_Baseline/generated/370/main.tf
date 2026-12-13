provider "aws" {
  region = "us-east-1"
}

resource "aws_lightsail_database" "postgres_db" {
  instance_name            = "my-postgres-db"
  availability_zone        = "us-east-1a"
  backing_up               = false
  database_name            = "mydatabase"
  port                     = 5432
  username                 = "dbadmin"
  password                 = "SuperSecretPassword123!"
  engine                  = "PostgreSQL"
  bundle_id                = "micro_1_0"
  
  # Enable applying changes immediately
  apply_immediately        = true
}

resource "aws_lightsail_instance" "db_instance" {
  name               = "my-lightsail-db-instance"
  availability_zone  = "us-east-1a"
  bundle_id         = "nano_2_0"
  blueprint_id      = "os_ubuntu_20_04"
}

resource "aws_iam_role" "db_role" {
  name               = "lightsail_postgres_role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Effect    = "Allow"
      Sid       = "
      Principal = {
        Service = "lightsail.amazonaws.com"
      }
    }]
  })
}

output "database_endpoint" {
  value = aws_lightsail_database.postgres_db.endpoint
}