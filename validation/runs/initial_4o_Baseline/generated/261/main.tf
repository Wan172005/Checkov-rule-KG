provider "aws" {
  region = "us-west-2"
}

resource "aws_iam_group" "basic_group" {
  name = "basic_iam_group"
}

resource "aws_iam_user" "user1" {
  name = "user1"
}

resource "aws_iam_user" "user2" {
  name = "user2"
}

resource "aws_iam_group_membership" "group_membership" {
  group = aws_iam_group.basic_group.name
  users = [
    aws_iam_user.user1.name,
    aws_iam_user.user2.name,
  ]
}