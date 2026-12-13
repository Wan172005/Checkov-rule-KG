provider "aws" {
  region = "us-west-2"
}

resource "aws_efs_file_system" "example" {
  lifecycle_policy {
    transition_to_ia = "AFTER_7_DAYS"
  }
  
  tags = {
    Name = "example-efs"
  }
}

resource "aws_efs_mount_target" "example" {
  file_system_id = aws_efs_file_system.example.id
  subnet_id      = "subnet-xxxxxxxx"  # Replace with a valid subnet ID

  security_groups = ["sg-xxxxxxxx"] # Replace with a valid security group ID
}