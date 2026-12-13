# Configure the AWS provider
provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

# Create an IAM user
resource "aws_iam_user" "basic_user" {
  name = "basic-user-example" # Name of the IAM user
  path = "/"                  # Path for the IAM user (default is "/")

  tags = {
    Environment = "Development"
    Team        = "DevOps"
  }
}