# Configure the AWS provider
provider "aws" {
  region = "us-east-1"
}

# Fetch available Availability Zones
data "aws_availability_zones" "available" {
  state = "available"

  filter {
    name   = "opt-in-status"
    values = ["opt-in-not-required"]
  }
}

# Create a Lightsail Disk resource
resource "aws_lightsail_disk" "example_disk" {
  name              = "example-disk"
  size_in_gb        = 20
  availability_zone = data.aws_availability_zones.available.names[0]

  # Optional tags for metadata
  tags = {
    Environment = "Production"
    Project     = "LightsailDiskDemo"
  }
}