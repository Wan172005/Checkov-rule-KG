terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 4.0"
    }
  }
}

provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

# Create IAM Users
resource "aws_iam_user" "user_one" {
  name = "user_one"
  path = "/"

  tags = {
    environment = "development"
    role        = "developer"
  }
}

resource "aws_iam_user" "user_two" {
  name = "user_two"
  path = "/"

  tags = {
    environment = "development"
    role        = "developer"
  }
}

# Create IAM Group
resource "aws_iam_group" "developers_group" {
  name = "developers"
  path = "/"
}

# Associate IAM Users with IAM Group
resource "aws_iam_group_membership" "developers_membership" {
  name  = "developers-membership"
  group = aws_iam_group.developers_group.name

  users = [
    aws_iam_user.user_one.name,
    aws_iam_user.user_two.name,
  ]
}