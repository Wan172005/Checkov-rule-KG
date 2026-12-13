provider "aws" {
  region = "us-east-1"
}

resource "aws_elasticache_user" "existing_user" {
  user_id       = "existingUserID"
  user_name     = "existingUserName"
  access_string = "on ~app::* -@all +@read +@hash +@bitmap +@geo -setbit -bitfield -hset -hsetnx -hmset -hincrby -hincrbyfloat -hdel -bitop -geoadd -georadius -georadiusbymember"
  engine        = "redis"
  passwords     = ["securePassword123"]
}

resource "aws_elasticache_user_group" "existing_user_group" {
  engine        = "redis"
  user_group_id = "existingUserGroupID"
  user_ids      = [aws_elasticache_user.existing_user.user_id]

  lifecycle {
    ignore_changes = [user_ids]
  }
}

resource "aws_elasticache_user_group_association" "association" {
  user_group_id = aws_elasticache_user_group.existing_user_group.user_group_id
  user_id       = aws_elasticache_user.existing_user.user_id
}