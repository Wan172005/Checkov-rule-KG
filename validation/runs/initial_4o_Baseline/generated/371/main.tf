provider "aws" {
  region = "us-east-1"
}

resource "aws_lightsail_disk" "example" {
  disk_name            = "example-disk"
  bundle_id           = "nano_2_0"
  instance_name       = "example-instance"
  size_in_gb          = 20
  disk_snapshot_name   = null
  
  tags = {
    Name = "ExampleDisk"
  }
}