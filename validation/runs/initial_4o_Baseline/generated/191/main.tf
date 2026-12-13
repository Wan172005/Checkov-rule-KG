provider "aws" {
  region = "us-west-2" // Specify your desired region
}

resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"
}

resource "aws_subnet" "private_subnet_1" {
  vpc_id     = aws_vpc.main.id
  cidr_block = "10.0.1.0/24"
  availability_zone = "us-west-2a"
}

resource "aws_subnet" "private_subnet_2" {
  vpc_id     = aws_vpc.main.id
  cidr_block = "10.0.2.0/24"
  availability_zone = "us-west-2b"
}

resource "aws_security_group" "instance_sg" {
  vpc_id = aws_vpc.main.id

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks  = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks  = ["0.0.0.0/0"]
  }
}

resource "aws_efs_file_system" "my_efs" {
  performance_mode = "generalPurpose"
}

resource "aws_efs_mount_target" "mount_target_1" {
  file_system_id = aws_efs_file_system.my_efs.id
  subnet_id      = aws_subnet.private_subnet_1.id
}

resource "aws_efs_mount_target" "mount_target_2" {
  file_system_id = aws_efs_file_system.my_efs.id
  subnet_id      = aws_subnet.private_subnet_2.id
}

resource "aws_instance" "linux_instance_1" {
  ami           = "ami-0c55b159cbfafe1f0" // Latest Amazon Linux 2 AMI ID (update as per your region)
  instance_type = "t2.micro"
  subnet_id     = aws_subnet.private_subnet_1.id
  security_groups = [aws_security_group.instance_sg.name]

  tags = {
    Name = "LinuxInstance1"
  }
}

resource "aws_instance" "linux_instance_2" {
  ami           = "ami-0c55b159cbfafe1f0" // Latest Amazon Linux 2 AMI ID (update as per your region)
  instance_type = "t2.micro"
  subnet_id     = aws_subnet.private_subnet_2.id
  security_groups = [aws_security_group.instance_sg.name]

  tags = {
    Name = "LinuxInstance2"
  }
}