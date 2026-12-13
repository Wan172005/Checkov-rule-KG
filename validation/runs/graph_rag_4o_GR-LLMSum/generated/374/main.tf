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

# Create a Lightsail instance
resource "aws_lightsail_instance" "example_instance" {
  name              = "example-instance"
  availability_zone = data.aws_availability_zones.available.names[0]
  blueprint_id      = "amazon_linux_2" # Replace with desired blueprint ID
  bundle_id         = "nano_3_0"       # Replace with desired bundle ID
  key_pair_name     = "example-key-pair" # Replace with your key pair name

  tags = {
    Environment = "Production"
    Project     = "LightsailExample"
  }
}

# Create multiple Lightsail disks
resource "aws_lightsail_disk" "disk1" {
  name              = "example-disk-1"
  size_in_gb        = 20
  availability_zone = data.aws_availability_zones.available.names[0]

  tags = {
    Environment = "Production"
    Project     = "LightsailExample"
  }
}

resource "aws_lightsail_disk" "disk2" {
  name              = "example-disk-2"
  size_in_gb        = 50
  availability_zone = data.aws_availability_zones.available.names[0]

  tags = {
    Environment = "Production"
    Project     = "LightsailExample"
  }
}

# Attach disks to the Lightsail instance
resource "aws_lightsail_disk_attachment" "attachment1" {
  disk_name     = aws_lightsail_disk.disk1.name
  instance_name = aws_lightsail_instance.example_instance.name
  disk_path     = "/dev/xvdf"
}

resource "aws_lightsail_disk_attachment" "attachment2" {
  disk_name     = aws_lightsail_disk.disk2.name
  instance_name = aws_lightsail_instance.example_instance.name
  disk_path     = "/dev/xvdg"
}