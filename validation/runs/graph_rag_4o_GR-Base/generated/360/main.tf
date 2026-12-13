provider "aws" {
  region = "us-east-1"
}

resource "aws_lightsail_instance" "example_instance" {
  name              = "example-instance"
  availability_zone = "us-east-1a"
  blueprint_id      = "amazon_linux_2"
  bundle_id         = "nano_3_0"
  key_pair_name     = "example-key-pair"

  tags = {
    Environment = "Production"
    Project     = "LightsailExample"
  }
}

resource "aws_lightsail_database" "example_database" {
  relational_database_name = "example-database"
  availability_zone        = "us-east-1a"
  master_database_name     = "exampledb"
  master_password          = "securepassword123!"
  master_username          = "admin"
  blueprint_id             = "mysql_8_0"
  bundle_id                = "micro_1_0"
  backup_retention_enabled = true

  tags = {
    Environment = "Production"
    Project     = "LightsailExample"
  }
}