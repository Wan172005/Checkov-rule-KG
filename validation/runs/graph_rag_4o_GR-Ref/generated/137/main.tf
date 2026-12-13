provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

# Create an ElastiCache user
resource "aws_elasticache_user" "example_user" {
  user_id       = "exampleUserID"
  user_name     = "exampleuser"
  access_string = "on ~app::* -@all +@read +@hash +@bitmap +@geo -setbit -bitfield -hset -hsetnx -hmset -hincrby -hincrbyfloat -hdel -bitop -geoadd -georadius -georadiusbymember"
  engine        = "redis"
  passwords     = ["examplePassword123"]
}

# Create an ElastiCache user group
resource "aws_elasticache_user_group" "example_user_group" {
  engine        = "redis"
  user_group_id = "exampleUserGroupID"
  user_ids      = [aws_elasticache_user.example_user.user_id]

  tags = {
    Environment = "Production"
    Project     = "ElastiCacheSetup"
  }
}