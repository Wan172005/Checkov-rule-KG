provider "aws" {
  region = "us-west-2"
}

resource "aws_efs_file_system" "example" {
  creation_token = "example-efs"

  tags = {
    Name        = "ExampleEFS"
    Environment = "Production"
  }
}