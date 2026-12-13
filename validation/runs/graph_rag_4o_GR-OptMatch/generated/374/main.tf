# Provider Configuration
provider "aws" {
  region = "us-east-1" # Lightsail is supported in this region
}

# Data source to fetch available availability zones
data "aws_availability_zones" "available" {
  state = "available"

  filter {
    name   = "opt-in-status"
    values = ["opt-in-not-required"]
  }
}

# Lightsail Instance
resource "aws_lightsail_instance" "example_instance" {
  name              = "example-instance"
  availability_zone = data.aws_availability_zones.available.names[0]
  blueprint_id      = "amazon_linux_2" # Example blueprint ID
  bundle_id         = "nano_3_0"       # Example bundle ID
  tags = {
    Environment = "Production"
    Project     = "LightsailDemo"
  }
}

# Lightsail Disk 1
resource "aws_lightsail_disk" "disk1" {
  name              = "example-disk-1"
  size_in_gb        = 20
  availability_zone = data.aws_availability_zones.available.names[0]
  tags = {
    Environment = "Production"
    Project     = "LightsailDemo"
  }
}

# Lightsail Disk 2
resource "aws_lightsail_disk" "disk2" {
  name              = "example-disk-2"
  size_in_gb        = 50
  availability_zone = data.aws_availability_zones.available.names[0]
  tags = {
    Environment = "Production"
    Project     = "LightsailDemo"
  }
}

# Attach Disk 1 to the Lightsail Instance
resource "aws_lightsail_disk_attachment" "attachment1" {
  disk_name     = aws_lightsail_disk.disk1.name
  instance_name = aws_lightsail_instance.example_instance.name
  disk_path     = "/dev/xvdf"
}

# Attach Disk 2 to the Lightsail Instance
resource "aws_lightsail_disk_attachment" "attachment2" {
  disk_name     = aws_lightsail_disk.disk2.name
  instance_name = aws_lightsail_instance.example_instance.name
  disk_path     = "/dev/xvdg"
}