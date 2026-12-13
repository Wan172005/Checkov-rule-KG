provider "aws" {
  region = "us-east-1"
}

resource "aws_elasticache_user" "authenticated_user" {
  user_id       = "authUserID"
  user_name     = "authUser"
  access_string = "on ~app::* -@all +@read +@hash +@bitmap +@geo -setbit -bitfield -hset -hsetnx -hmset -hincrby -hincrbyfloat -hdel -bitop -geoadd -georadius -georadiusbymember"
  engine        = "redis"
  passwords     = ["securePassword123"]
}

resource "aws_elasticache_user_group" "user_group" {
  engine        = "redis"
  user_group_id = "authUserGroupID"
  user_ids      = [aws_elasticache_user.authenticated_user.user_id]
}

resource "aws_elasticache_user_group_association" "user_group_association" {
  user_group_id = aws_elasticache_user_group.user_group.user_group_id
  user_id       = aws_elasticache_user.authenticated_user.user_id
}