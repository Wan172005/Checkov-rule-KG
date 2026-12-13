provider "aws" {
  region = "us-east-1"
}

resource "aws_lightsail_instance" "web_server" {
  name              = "web-server-instance"
  availability_zone = "us-east-1a"
  blueprint_id      = "amazon_linux_2" # Example blueprint for a Linux server
  bundle_id         = "nano_3_0"       # Example bundle for a small instance
  key_pair_name     = "my-key-pair"    # Replace with your Lightsail key pair name

  tags = {
    Environment = "Production"
    Application = "WebServer"
  }
}

resource "aws_lightsail_database" "mysql_database" {
  relational_database_name = "mysql-database"
  availability_zone        = "us-east-1a"
  master_database_name     = "main_db"
  master_password          = "securepassword123!" # Replace with a secure password
  master_username          = "admin"
  blueprint_id             = "mysql_8_0"          # MySQL version 8.0
  bundle_id                = "micro_1_0"         # Example bundle for a small database
  publicly_accessible      = true                # Allow access outside Lightsail resources

  tags = {
    Environment = "Production"
    Application = "Database"
  }
}