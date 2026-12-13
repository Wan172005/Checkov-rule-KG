provider "aws" {
  region = "us-west-2"
}

resource "aws_efs_file_system" "example" {
  creation_token = "my-unique-token"

  tags = {
    Name        = "MyEFSFileSystem"
    Environment = "Production"
    Project     = "TerraformDemo"
  }
}