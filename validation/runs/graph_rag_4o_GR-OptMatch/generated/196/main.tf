provider "aws" {
  region = "us-east-1"
}

# Create an ElastiCache user with password authentication
resource "aws_elasticache_user" "example_user" {
  user_id       = "exampleUserID"
  user_name     = "exampleuser"
  access_string = "on ~app::* -@all +@read +@hash +@bitmap +@geo -setbit -bitfield -hset -hsetnx -hmset -hincrby -hincrbyfloat -hdel -bitop -geoadd -georadius -georadiusbymember"
  engine        = "redis"

  authentication_mode {
    type      = "password"
    passwords = ["password123", "password456"]
  }
}

# Create an ElastiCache user group (optional)
resource "aws_elasticache_user_group" "example_group" {
  engine        = "redis"
  user_group_id = "exampleUserGroupID"
  user_ids      = [aws_elasticache_user.example_user.user_id]

  lifecycle {
    ignore_changes = [user_ids]
  }
}

# Associate the user with the user group (optional)
resource "aws_elasticache_user_group_association" "example_association" {
  user_group_id = aws_elasticache_user_group.example_group.user_group_id
  user_id       = aws_elasticache_user.example_user.user_id
}