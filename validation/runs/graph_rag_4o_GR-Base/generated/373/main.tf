provider "aws" {
  region = "us-east-1"
}

# Create a Lightsail Instance
resource "aws_lightsail_instance" "example_instance" {
  name              = "example-instance"
  availability_zone = "us-east-1a"
  blueprint_id      = "amazon_linux_2" # Example blueprint ID
  bundle_id         = "nano_2_0"       # Example bundle ID
  key_pair_name     = "example-key-pair" # Replace with your key pair name

  tags = {
    environment = "production"
  }
}

# Create a Lightsail Disk
resource "aws_lightsail_disk" "example_disk" {
  name              = "example-disk"
  size_in_gb        = 20
  availability_zone = aws_lightsail_instance.example_instance.availability_zone

  tags = {
    environment = "production"
  }
}

# Attach the Disk to the Lightsail Instance
resource "aws_lightsail_disk_attachment" "example_attachment" {
  disk_name    = aws_lightsail_disk.example_disk.name
  instance_name = aws_lightsail_instance.example_instance.name
}