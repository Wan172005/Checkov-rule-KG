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

# Create Lightsail instance
resource "aws_lightsail_instance" "example_instance" {
  name              = "example-instance"
  availability_zone = data.aws_availability_zones.available.names[0]
  blueprint_id      = "amazon_linux_2"
  bundle_id         = "nano_3_0"
}

# Create first Lightsail disk
resource "aws_lightsail_disk" "disk1" {
  name              = "example-disk1"
  size_in_gb        = 20
  availability_zone = data.aws_availability_zones.available.names[0]
}

# Create second Lightsail disk
resource "aws_lightsail_disk" "disk2" {
  name              = "example-disk2"
  size_in_gb        = 50
  availability_zone = data.aws_availability_zones.available.names[0]
}

# Attach first disk to the instance
resource "aws_lightsail_disk_attachment" "disk1_attachment" {
  disk_name     = aws_lightsail_disk.disk1.name
  instance_name = aws_lightsail_instance.example_instance.name
  disk_path     = "/dev/xvdf"
}

# Attach second disk to the instance
resource "aws_lightsail_disk_attachment" "disk2_attachment" {
  disk_name     = aws_lightsail_disk.disk2.name
  instance_name = aws_lightsail_instance.example_instance.name
  disk_path     = "/dev/xvdg"
}