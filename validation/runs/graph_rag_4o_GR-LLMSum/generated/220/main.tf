# Provider Configuration
provider "aws" {
  region = "us-east-1"
}

# PostgreSQL RDS Instance
resource "aws_db_instance" "postgres_instance" {
  allocated_storage      = 20
  db_name                = "my_postgres_db"
  engine                 = "postgres"
  engine_version         = "13.4" # Specify a valid PostgreSQL version
  instance_class         = "db.t3.micro"
  username               = "admin"
  password               = "securepassword123"
  parameter_group_name   = "default.postgres13"
  publicly_accessible    = false
  multi_az               = false
  backup_retention_period = 7
  skip_final_snapshot    = true

  tags = {
    Name = "PostgresInstance"
    Environment = "Development"
  }
}

# Output the endpoint of the RDS instance
output "db_instance_endpoint" {
  value = aws_db_instance.postgres_instance.endpoint
}