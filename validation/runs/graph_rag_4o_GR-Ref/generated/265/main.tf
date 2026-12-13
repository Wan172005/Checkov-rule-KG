# Configure the AWS provider
provider "aws" {
  region = "us-east-1"
}

# Create an IAM user
resource "aws_iam_user" "example_user" {
  name = "example-user"
  path = "/example/"

  tags = {
    Environment = "Development"
    Owner       = "Terraform"
  }
}

# Output the IAM user's name
output "iam_user_name" {
  value = aws_iam_user.example_user.name
}