provider "aws" {
  region = "us-west-2"
}

resource "aws_elasticache_user_group" "example_user_group" {
  user_group_id = "existing-user-group-id"
}

resource "aws_elasticache_user" "example_user" {
  user_id = "existing-user-id"
}

resource "aws_elasticache_user_group_user_association" "example_association" {
  user_group_id = aws_elasticache_user_group.example_user_group.user_group_id
  user_id       = aws_elasticache_user.example_user.user_id
}