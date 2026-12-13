provider "aws" {
  region = "us-east-1"
}

# Fetch available availability zones
data "aws_availability_zones" "available" {
  state = "available"

  filter {
    name   = "opt-in-status"
    values = ["opt-in-not-required"]
  }
}

# Create a Lightsail Disk
resource "aws_lightsail_disk" "example_disk" {
  name              = "example-disk"
  size_in_gb        = 20
  availability_zone = data.aws_availability_zones.available.names[0]

  tags = {
    Environment = "Test"
    Purpose     = "ExampleDisk"
  }
}

# Create a Lightsail Instance
resource "aws_lightsail_instance" "example_instance" {
  name              = "example-instance"
  availability_zone = data.aws_availability_zones.available.names[0]
  blueprint_id      = "amazon_linux_2"
  bundle_id         = "nano_3_0"

  tags = {
    Environment = "Test"
    Purpose     = "ExampleInstance"
  }
}

# Attach the Lightsail Disk to the Lightsail Instance
resource "aws_lightsail_disk_attachment" "example_attachment" {
  disk_name     = aws_lightsail_disk.example_disk.name
  instance_name = aws_lightsail_instance.example_instance.name
  disk_path     = "/dev/xvdf"
}