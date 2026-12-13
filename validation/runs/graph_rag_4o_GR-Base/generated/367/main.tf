provider "aws" {
  region = "us-east-1"
}

resource "aws_lightsail_instance" "web_server" {
  name              = "web-server-instance"
  availability_zone = "us-east-1a"
  blueprint_id      = "amazon_linux_2" # Example blueprint ID for Amazon Linux 2
  bundle_id         = "nano_3_0"       # Example bundle ID for a small instance
  key_pair_name     = "my-key-pair"    # Replace with your actual key pair name

  tags = {
    Name = "WebServer"
    Environment = "Production"
  }
}

resource "aws_lightsail_database" "mysql_database" {
  relational_database_name = "mysql-database"
  availability_zone        = "us-east-1a"
  master_database_name     = "masterdb"
  master_password          = "StrongPassword123!" # Replace with a secure password
  master_username          = "admin"
  blueprint_id             = "mysql_8_0"          # Example blueprint ID for MySQL 8.0
  bundle_id                = "micro_1_0"         # Example bundle ID for a small database

  tags = {
    Name = "MySQLDatabase"
    Environment = "Production"
  }
}