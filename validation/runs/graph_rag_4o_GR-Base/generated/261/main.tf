terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

# Create IAM Group
resource "aws_iam_group" "basic_group" {
  name = "basic-group"
}

# Create IAM User 1
resource "aws_iam_user" "user_one" {
  name = "user-one"
  path = "/users/"
}

# Create IAM User 2
resource "aws_iam_user" "user_two" {
  name = "user-two"
  path = "/users/"
}

# Add Users to the Group
resource "aws_iam_group_membership" "group_membership" {
  name  = "basic-group-membership"
  group = aws_iam_group.basic_group.name

  users = [
    aws_iam_user.user_one.name,
    aws_iam_user.user_two.name,
  ]
}