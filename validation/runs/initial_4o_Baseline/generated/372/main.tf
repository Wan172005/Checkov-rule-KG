provider "aws" {
  region = "us-east-1"
}

resource "aws_lightsail_instance" "example_instance" {
  name              = "example-instance"
  availability_zone = "us-east-1a"
  instance_type    = "micro"
  blueprint_id     = "amazon_linux"

  tags = {
    Name = "ExampleInstance"
  }
}

resource "aws_lightsail_disk" "example_disk" {
  name              = "example-disk"
  availability_zone = "us-east-1a"
  size_in_gb       = 20

  tags = {
    Name = "ExampleDisk"
  }
}

resource "aws_lightsail_disk_attachment" "example_attachment" {
  disk_name      = aws_lightsail_disk.example_disk.name
  instance_name  = aws_lightsail_instance.example_instance.name
  is_from_snapshot = false
}