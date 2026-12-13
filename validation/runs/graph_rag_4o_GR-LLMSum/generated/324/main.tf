provider "aws" {
  region = "us-east-1"
}

resource "random_pet" "rds_identifier" {
  length = 2
}

resource "random_password" "rds_password" {
  length           = 16
  special          = true
  override_special = "_%@"
}

resource "aws_db_instance" "example" {
  identifier                  = random_pet.rds_identifier.id
  allocated_storage           = 20
  engine                      = "mysql"
  engine_version              = "8.0.28"
  instance_class              = "db.t3.micro"
  username                    = "admin"
  password                    = random_password.rds_password.result
  publicly_accessible         = false
  storage_encrypted           = true
  backup_retention_period     = 7
  skip_final_snapshot         = true
  apply_immediately           = true

  tags = {
    Name = "Random-RDS-Instance"
  }
}

output "rds_identifier" {
  value = aws_db_instance.example.identifier
}

output "rds_password" {
  value       = random_password.rds_password.result
  sensitive   = true
}