provider "aws" {
  region = "us-east-1"
}

resource "aws_lightsail_database" "my_postgres_db" {
  name              = "myPostgresDB"
  blueprint_id     = "postgresql"
  bundle_id        = "medium_1_0"  # You can choose the appropriate bundle id as needed
  user              = "postgres"
  password          = "MySuperSecretPassword"  # Ensure this is securely managed

  final_snapshot   = true

  tags = {
    Name = "MyPostgresDatabase"
  }
}

resource "aws_lightsail_instance" "database_instance" {
  name              = "myPostgresInstance"
  availability_zone = "us-east-1a"
  blueprint_id     = "linux_unamanged" 
  bundle_id        = "nano_2_0"  # You can choose the appropriate bundle id as needed

  key_pair_name = aws_lightsail_key_pair.my_key_pair.name

  tags = {
    Name = "MyDatabaseInstance"
  }
}

resource "aws_lightsail_key_pair" "my_key_pair" {
  name = "myKeyPair"
  public_key = file("~/.ssh/id_rsa.pub")  # Path to your public SSH key
}