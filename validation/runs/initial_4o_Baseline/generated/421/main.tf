provider "aws" {
  region = "us-east-1"
}

resource "aws_efs_file_system" "my_efs" {
  creation_token = "my-efs-token"

  tags = {
    Name        = "MyEFS"
    Environment = "Production"
    Project     = "MyProject"
  }
}

output "efs_id" {
  value = aws_efs_file_system.my_efs.id
}