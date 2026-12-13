provider "aws" {
  region = "us-east-1"
}

resource "aws_elasticache_user" "authenticated_user" {
  user_id       = "exampleUserID"
  user_name     = "exampleuser"
  access_string = "on ~app::* -@all +@read +@hash +@bitmap +@geo -setbit -bitfield -hset -hsetnx -hmset -hincrby -hincrbyfloat -hdel -bitop -geoadd -georadius -georadiusbymember"
  engine        = "redis"

  authentication_mode {
    type      = "password"
    passwords = ["password123", "password456"]
  }

  tags = {
    Environment = "Production"
    Project     = "ElastiCacheAuth"
  }
}