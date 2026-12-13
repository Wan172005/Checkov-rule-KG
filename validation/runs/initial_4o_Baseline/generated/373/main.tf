provider "aws" {
  region = "us-east-1"
  profile = "default"
}

resource "aws_lightsail_instance" "my_instance" {
  name              = "my-compute-instance"
  availability_zone = "us-east-1a"
  blueprint_id     = "ubuntu_20_04"
  bundle_id        = "micro_2_0"

  tags = {
    Name = "MyComputeInstance"
  }
}

resource "aws_lightsail_disk" "my_storage" {
  name              = "my-storage-unit"
  size_in_gb       = 50
  availability_zone = "us-east-1a"
  
  tags = {
    Name = "MyStorageUnit"
  }
}

resource "aws_lightsail_disk_attachment" "my_attachment" {
  disk_name     = aws_lightsail_disk.my_storage.name
  instance_name = aws_lightsail_instance.my_instance.name
}