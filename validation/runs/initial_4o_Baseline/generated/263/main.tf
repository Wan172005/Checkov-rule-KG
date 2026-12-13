provider "aws" {
  region = "us-west-2"
}

resource "aws_iam_user" "basic_user" {
  name = "basic-ssh-user"
}

resource "aws_iam_access_key" "basic_user_key" {
  user = aws_iam_user.basic_user.name
}

resource "aws_iam_user_ssh_key" "basic_user_ssh_key" {
  user    = aws_iam_user.basic_user.name
  key     = file("~/.ssh/id_rsa.pub")  # Make sure the public key exists
}