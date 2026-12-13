provider "aws" {
  region = "us-west-2"
}

resource "aws_elasticache_user_group" "example" {
  user_group_id = "example-user-group"

  tags = {
    Name = "example-user-group"
  }
}

resource "aws_elasticache_user" "user1" {
  user_id      = "user1"
  user_group_id = aws_elasticache_user_group.example.user_group_id
  engine       = "redis"
  access_string = "on ~* &*"
}

resource "aws_elasticache_user" "user2" {
  user_id      = "user2"
  user_group_id = aws_elasticache_user_group.example.user_group_id
  engine       = "redis"
  access_string = "on ~* &*"
}

resource "aws_elasticache_user" "user3" {
  user_id      = "user3"
  user_group_id = aws_elasticache_user_group.example.user_group_id
  engine       = "redis"
  access_string = "on ~* &*"
}