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

# Create IAM Users
resource "aws_iam_user" "user_one" {
  name = "user-one"

  tags = {
    Environment = "Development"
    Role        = "Developer"
  }
}

resource "aws_iam_user" "user_two" {
  name = "user-two"

  tags = {
    Environment = "Development"
    Role        = "Developer"
  }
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