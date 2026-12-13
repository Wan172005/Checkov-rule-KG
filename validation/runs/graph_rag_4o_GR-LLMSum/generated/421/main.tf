provider "aws" {
  region = "us-west-2"
}

resource "aws_efs_file_system" "example" {
  creation_token = "my-unique-efs-token"

  tags = {
    Name        = "MyEFSFileSystem"
    Environment = "Production"
    Team        = "DevOps"
  }
}