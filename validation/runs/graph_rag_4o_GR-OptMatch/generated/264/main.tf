provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_group" "basic_group" {
  name = "basic-iam-group"
  path = "/users/"
}