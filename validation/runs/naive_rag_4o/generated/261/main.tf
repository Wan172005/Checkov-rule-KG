provider "aws" {
  region = "us-east-1"
}

# Create an IAM group
resource "aws_iam_group" "basic_group" {
  name = "basic-group"
  path = "/users/"
}

# Create IAM user 1
resource "aws_iam_user" "user_one" {
  name = "user-one"
  path = "/users/"
}

# Create IAM user 2
resource "aws_iam_user" "user_two" {
  name = "user-two"
  path = "/users/"
}

# Add users to the IAM group
resource "aws_iam_group_membership" "group_membership" {
  name  = "basic-group-membership"
  users = [
    aws_iam_user.user_one.name,
    aws_iam_user.user_two.name,
  ]
  group = aws_iam_group.basic_group.name
}