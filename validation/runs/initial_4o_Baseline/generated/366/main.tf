provider "aws" {
  region = "us-east-1"
}

resource "aws_lightsail_database" "my_database" {
  instance_name = "my-managed-database"
  blueprint_id  = "mysql_8_0"  # Specify the database blueprint
  bundle_id     = "medium_2_0"  # Specify the desired bundle
  user_name     = "db_user"      # Default database user
  password      = "db_password"   # Database password
  public_access = true             # Allow public access (set to false for private)
}

resource "aws_lightsail_instance" "my_instance" {
  name              = "my-lightail-instance"
  blueprint_id      = "ubuntu_20_04" # Specify the OS blueprint
  bundle_id         = "nano_2_0"      # Specify the instance bundle
  availability_zone = "us-east-1a"

  key_pair_name = "my-key-pair"      # Ensure you have created a key pair for SSH access

  tags = {
    Name = "My Lightsail Instance"
  }
}