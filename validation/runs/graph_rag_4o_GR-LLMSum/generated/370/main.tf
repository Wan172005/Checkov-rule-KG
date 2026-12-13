provider "aws" {
  region = "us-east-1"
}

resource "aws_lightsail_database" "postgres_db" {
  relational_database_name = "my-postgres-db"
  availability_zone        = "us-east-1a"
  master_database_name     = "mydb"
  master_password          = "securepassword123!"
  master_username          = "admin"
  blueprint_id             = "postgres_12"
  bundle_id                = "micro_1_0"
  apply_immediately        = true

  tags = {
    Environment = "Production"
    Project     = "LightsailPostgres"
  }
}