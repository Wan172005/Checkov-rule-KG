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

# Lightsail Instance (Compute Service)
resource "aws_lightsail_instance" "compute_instance" {
  name              = "lightsail-compute"
  availability_zone = data.aws_availability_zones.available.names[0]
  blueprint_id      = "amazon_linux_2" # Example blueprint ID
  bundle_id         = "nano_3_0"       # Example bundle ID

  tags = {
    Environment = "Production"
    Service     = "Compute"
  }
}

# Lightsail Disk (Storage Unit)
resource "aws_lightsail_disk" "storage_disk" {
  name              = "lightsail-storage"
  size_in_gb        = 20
  availability_zone = data.aws_availability_zones.available.names[0]
  attached_to       = aws_lightsail_instance.compute_instance.name

  tags = {
    Environment = "Production"
    Service     = "Storage"
  }
}