# Configure the AWS provider
provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

# Create an IAM group
resource "aws_iam_group" "developers" {
  name = "developers"
  path = "/"
}