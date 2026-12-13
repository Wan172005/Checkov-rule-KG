provider "aws" {
  region = "us-west-2"
}

resource "aws_lightsail_instance" "my_instance" {
  name              = "my-lightsail-instance"
  availability_zone = "us-west-2a"
  blueprint_id     = "stringy-mysql-8-0"
  bundle_id        = "nano_2_0"
}

resource "aws_lightsail_database" "my_database" {
  name              = "my-database"
  size              = "micro"
  engine            = "MySQL"
  username          = "admin"
  password          = "mysecurepassword123"
  available_zone    = "us-west-2a"
  instance_port     = 3306
  tags = {
    Name = "MyDatabase"
  }
}

output "instance_address" {
  value = aws_lightsail_instance.my_instance.public_ip_address
}

output "database_endpoint" {
  value = aws_lightsail_database.my_database.endpoint
}