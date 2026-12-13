# Configure the AWS provider
provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

# Create a basic IAM user
resource "aws_iam_user" "basic_user" {
  name = "basic-user" # Name of the IAM user
  path = "/"          # Default path for the user

  tags = {
    Environment = "Development"
    Team        = "DevOps"
  }
}