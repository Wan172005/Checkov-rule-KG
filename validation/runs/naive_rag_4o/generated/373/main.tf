provider "aws" {
  region = "us-east-2" # Lightsail is supported in limited regions; ensure this is valid.
}

data "aws_availability_zones" "available" {
  state = "available"

  filter {
    name   = "opt-in-status"
    values = ["opt-in-not-required"]
  }
}

resource "aws_lightsail_instance" "compute_instance" {
  name              = "lightsail-compute-instance"
  availability_zone = data.aws_availability_zones.available.names[0]
  blueprint_id      = "amazon_linux_2" # Replace with a valid blueprint ID from AWS CLI.
  bundle_id         = "nano_2_0"       # Replace with a valid bundle ID from AWS CLI.
  key_pair_name     = "my-key-pair"    # Replace with your Lightsail key pair name.

  tags = {
    Environment = "Production"
  }
}

resource "aws_lightsail_disk" "storage_disk" {
  name              = "lightsail-storage-disk"
  size_in_gb        = 20
  availability_zone = aws_lightsail_instance.compute_instance.availability_zone

  tags = {
    Environment = "Production"
  }
}

resource "aws_lightsail_disk_attachment" "disk_attachment" {
  disk_name   = aws_lightsail_disk.storage_disk.name
  instance_name = aws_lightsail_instance.compute_instance.name
}