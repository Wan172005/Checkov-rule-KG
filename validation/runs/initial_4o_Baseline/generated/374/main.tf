provider "aws" {
  region = "us-east-1"
}

resource "aws_lightsail_instance" "my_instance" {
  name              = "my-lightsail-instance"
  availability_zone = "us-east-1a"
  instance_plan    = "nano_2_0"
  instance_type    = "Linux/Unix"
  
  user_data = <<-EOF
              #!/bin/bash
              echo "Hello, World!" > index.html
              nohup python -m SimpleHTTPServer 80 &
              EOF

  tags = {
    Name = "My Lightsail Instance"
  }
}

resource "aws_lightsail_disk" "disk_1" {
  name              = "my-disk-1"
  attached_to       = aws_lightsail_instance.my_instance.name
  disk_size_in_gb   = 20
  availability_zone  = "us-east-1a"
  tags = {
    Name = "My Disk 1"
  }
}

resource "aws_lightsail_disk" "disk_2" {
  name              = "my-disk-2"
  attached_to       = aws_lightsail_instance.my_instance.name
  disk_size_in_gb   = 30
  availability_zone  = "us-east-1a"
  tags = {
    Name = "My Disk 2"
  }
}