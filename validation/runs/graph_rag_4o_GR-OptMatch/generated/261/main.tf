# Provider Configuration
provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

# IAM Group
resource "aws_iam_group" "basic_group" {
  name = "basic-group"
  path = "/users/"
}

# IAM Users
resource "aws_iam_user" "user_one" {
  name = "user-one"
  path = "/users/"
  tags = {
    environment = "development"
  }
}

resource "aws_iam_user" "user_two" {
  name = "user-two"
  path = "/users/"
  tags = {
    environment = "development"
  }
}

# IAM Group Membership
resource "aws_iam_group_membership" "group_membership" {
  name  = "basic-group-membership"
  group = aws_iam_group.basic_group.name

  users = [
    aws_iam_user.user_one.name,
    aws_iam_user.user_two.name,
  ]
}