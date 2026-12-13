provider "aws" {
  region = "us-east-1"
}

resource "aws_efs_file_system" "example" {
  creation_token = "example-efs"

  lifecycle_policy {
    transition_to_ia = "AFTER_30_DAYS"
  }
}

resource "aws_efs_mount_target" "example" {
  file_system_id = aws_efs_file_system.example.id
  subnet_id      = "subnet-0abcd1234efgh5678" # Replace with your subnet ID

  security_groups = [aws_security_group.efs_sg.id]
}

resource "aws_security_group" "efs_sg" {
  name        = "efs_sg"
  description = "Allow access to EFS"
  vpc_id      = "vpc-0abcd1234efgh5678" # Replace with your VPC ID

  ingress {
    from_port   = 2049
    to_port     = 2049
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # Adjust the CIDR as per your network policy
  }
}