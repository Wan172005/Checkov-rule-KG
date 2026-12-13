provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

resource "aws_elasticache_user" "example_user" {
  user_id       = "exampleUserId"
  user_name     = "exampleUser"
  access_string = "on ~app::* -@all +@read +@hash +@bitmap +@geo -setbit -bitfield -hset -hsetnx -hmset -hincrby -hincrbyfloat -hdel -bitop -geoadd -georadius -georadiusbymember"
  engine        = "redis"
  passwords     = ["examplePassword123"]
}

resource "aws_elasticache_user_group" "example_user_group" {
  engine        = "redis"
  user_group_id = "exampleUserGroupId"
  user_ids      = [aws_elasticache_user.example_user.user_id]
}

resource "aws_elasticache_user_group_association" "example_association" {
  user_group_id = aws_elasticache_user_group.example_user_group.user_group_id
  user_id       = aws_elasticache_user.example_user.user_id
}