terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 4.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_user" "basic_user" {
  name = "basic_user"
  path = "/users/"

  tags = {
    environment = "development"
    team        = "engineering"
  }
}

resource "aws_iam_access_key" "basic_user_key" {
  user = aws_iam_user.basic_user.name
}