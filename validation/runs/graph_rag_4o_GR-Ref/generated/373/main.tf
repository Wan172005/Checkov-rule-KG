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

# Create a Lightsail Disk (Storage Unit)
resource "aws_lightsail_disk" "storage_unit" {
  name              = "lightsail-disk"
  size_in_gb        = 20
  availability_zone = data.aws_availability_zones.available.names[0]

  tags = {
    Environment = "Production"
    Purpose     = "Storage"
  }
}

# Create a Lightsail Instance (Compute Service)
resource "aws_lightsail_instance" "compute_service" {
  name              = "lightsail-instance"
  availability_zone = data.aws_availability_zones.available.names[0]
  blueprint_id      = "amazon_linux_2" # Example blueprint ID
  bundle_id         = "nano_3_0"       # Example bundle ID

  tags = {
    Environment = "Production"
    Purpose     = "Compute"
  }
}

# Attach the Disk to the Instance
resource "aws_lightsail_disk_attachment" "disk_attachment" {
  disk_name    = aws_lightsail_disk.storage_unit.name
  instance_name = aws_lightsail_instance.compute_service.name
}