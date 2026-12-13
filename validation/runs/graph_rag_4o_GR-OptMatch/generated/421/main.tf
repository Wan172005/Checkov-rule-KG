# Configure the AWS provider
provider "aws" {
  region = "us-west-2"
}

# Create an AWS EFS File System with tags
resource "aws_efs_file_system" "example" {
  creation_token = "example-efs-token"

  tags = {
    Name        = "ExampleEFS"
    Environment = "Production"
    Team        = "DevOps"
  }
}